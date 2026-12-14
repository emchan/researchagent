{% raw %}
# Snippets

**AI-generated — may have errors.** Source-grounded, annotated snippet atlas for the `hwaccel` subproject, produced 2026-12-08/09 from the 33+ repositories cloned under `git-repos/` (also reachable as `hwaccel/git-repos/`). Every code block below was extracted verbatim from a working tree at the commit named in its provenance line; line ranges are 1-based inclusive. Excerpts shortened from the original file are marked `abridged`; nothing is reconstructed. Claims are tagged `verified` (read in source at the named commit), `reported` (upstream comment/doc says so), `inferred` (reasoned from source structure), `unverified`, `not-checked`, or `no-snippet-found`. Canonical cross-references: [`kernels.md`](kernels.md) (kernel-family × backend master table), [`findings.md`](findings.md) (686 optimization/bug findings), [`collectives.md`](collectives.md), [`drivers.md`](drivers.md), the root [Academy](../../academy/index.html), and the `tensorverify` / sibling projects. This document does not duplicate those canonical tables; it adds per-snippet mechanism + annotation.

## Method and evidence discipline

- **Every snippet is real source** from a cloned repo at a named commit (`git rev-parse HEAD` per repo, 2026-12-08/09). Licenses are read from each repo's `LICENSE`/`LICENSE.txt`/`COPYING` file.
- **No invention.** Where a kernel family × backend combination has no source-present snippet in the clones, this atlas records `no snippet found` or `not-checked` rather than guessing. Repo inventory alone is not treated as proof of a kernel.
- **Fusion is not inferred from names.** The [Fused kernels](#fused-kernels) section separates source fusion, compiler fusion, vendor-primitive fusion, graph fusion, persistent/megakernels, and claimed-only, and records no-source/no-test/no-benchmark status honestly.
- **No speed rankings.** No performance claim is made anywhere in this document unless a measured, source-present benchmark is cited (and none is claimed here); comparisons describe structure, not speed.
- **Rendering:** H1 title `Snippets`; H2 per kernel family; H3 per snippet; fenced code blocks carry language tags; captions are visible per artifact. Generated HTML (`snippets.html`) is produced separately by `helpers/make_findings_html.py` per the README step 13 scaffolding requirements.

## Repositories cited (commit + license + access date)

All commits are `git -C <repo> rev-parse HEAD` as of 2026-12-08/09; accessed date 2026-12-08/09 for every row.

| Repo | HEAD commit | HEAD date | License (file) | Backend(s) represented here |
|---|---|---|---|---|
| llama-cpp | `713fee7fb05ceb2d5850dece2233019254da2055` | 2026-12-01 | MIT (`LICENSE`) | CUDA, HIP (build-time hipify), SYCL, Vulkan, OpenCL, Metal, WebGPU, CPU/AMX, CANN/ACLNN, MUSA (wrapper), Hexagon/Ethos-U/zDNN (vendor wrappers), RPC |
| pytorch | `80de7d1100e5d566c62be25bc8ccaf92ca9a32f4` | 2026-11-30 | BSD-style (`LICENSE`) | CUDA, ROCm/HIP (CK), XPU, CPU |
| vllm | `811325430da023b4b18761a04c99ad9f9353db7f` | 2026-12-01 | Apache-2.0 (`LICENSE`) | CUDA, ROCm/HIP, Triton, CPU |
| sglang | `be59d5659e8fbdea5bca75b4235db90dd409cf30` | 2026-12-01 | Apache-2.0 (`LICENSE`) | CUDA, ROCm (HIP/AITER), Triton |
| flash-attention | `373c36b34670919c3b0a2bcfe1e866aca4b7a4b7` | 2026-11-30 | BSD-3-Clause (`LICENSE`) | CUDA (FA2 sm80, FA3 sm90, FA4 CuTe-DSL) |
| cutlass | `3e81d0d41f8741918e7e4f83f37d219d0f3ea6dc` | 2026-12-01 | BSD-3-Clause (`LICENSE.txt`) | CUDA |
| deep-gemm | `09e7d8e7edfb12b84042526bff814844b2c1dbbf` | 2026-11-26 | MIT (`LICENSE`) | CUDA (sm100 tcgen05) |
| deep-ep | `091d508330867de3e77c00c2c1afda14bb6e1219` | 2026-11-27 | MIT (`LICENSE`) | CUDA (collectives/EP) |
| nccl | `351f33fd087e0c4d0cfb99f1c61dc13da7996c28` | 2026-11-23 | Apache-2.0 w/ NVIDIA terms (`LICENSE.txt`) | CUDA (collectives) |
| rccl | `57e58688f44c77076ad536ef1f6b68741fc6e694` | 2026-01-22 | MIT (Modifications, `LICENSE.txt`) | ROCm (collectives) |
| msccl | `ed4d30a87e955bdf76116242574908eb85dad32a` | 2026-08-24 | MIT + NVIDIA contributions (`LICENSE.txt`) | CUDA (collectives) |
| deepspeed | `c5423193a52109a8d12dd506f37a140688d19679` | 2026-11-29 | Apache-2.0 (`LICENSE`) | CUDA, CPU (optimizer) |
| triton | `a75aa4e54e4ba122de828ebc17aadcdc09dfd6c5` | 2026-12-01 | MIT (`LICENSE`) | Triton (portable GPU DSL) |
| sycl-tla | `6274f15daf19370d50ee803cf9676f88ef05151f` | 2026-11-30 | BSD-3-Clause (`LICENSE.txt`) | SYCL (Intel Xe/BMG) |
| sycl-compiler | `aee9e285a9a04dcd4f8260fd80142a64e5fb1247` | 2026-11-30 | Apache-2.0 w/ LLVM exceptions (`LICENSE.TXT`) | SYCL (compiler — no tensor kernels; noted) |
| jax | `64c594abe8fb850dbfe9349607585cc3fd0141fc` | 2026-11-30 | Apache-2.0 (`LICENSE`) | TPU (Pallas), GPU (Pallas) |
| transformers | `6e8080971c92aad57e61a62c4e684f7d7d3ab27f` | 2026-11-30 | Apache-2.0 (`LICENSE`) | Python-level only (no raw tensor kernels in clone; noted) |
| tgi | `b4adbf2f6e2e721280bd0ea5f91d70f7d033f5ed` | 2026-03-21 | Apache-2.0 (`LICENSE`) | Python-level (Gaudi backend; noted) |
| diffusers | `04b62f96b5654d5410ffd243da81e6ea3965b757` | 2026-12-01 | Apache-2.0 (`LICENSE`) | Python-level (no raw tensor kernels in clone; noted) |
| mindspore | `16873579685a1662f10ebd1df068bf512f211869` | 2026-10-28 | Apache-2.0 (`LICENSE`) | Graph-kernel fusion planner (host-side; noted) |
| mlc-llm | `ca6274826acda36fc87c9f40218a8819318ff6bb` | 2026-11-21 | Apache-2.0 (`LICENSE`) | TVM-dependent (no raw `.cu` in clone; noted) |
| mlx | `85e9a4ea9b9d9b2fe6f5d0a382f86671d30dea69` | 2026-12-06 | MIT (`LICENSE`) | Metal (Apple) |
| openvino | `06bc815e5a4d6b17abe436b2539b84ccc5ec3595` | 2026-12-07 | Apache-2.0 (`LICENSE`) | CPU (JIT/snippets emitter; oneDNN delegation noted) |
| directml | `8700779fe7a09ea7a007cf3d7ab4293c78e41017` | 2026-04-27 | MIT (`LICENSE`) | DirectX 12 (vendor metacommands; no kernel source in clone; noted) |
| tvm | `5c101a6c40b9c6e57b675eb38e14b53fbbd2db88` | 2026-12-07 | Apache-2.0 (`LICENSE`) | CUDA (CUTLASS wrappers), runtime |
| thunderkittens | `67845f5fa48d05343dbbc1ba1403f11061f08d2d` | 2026-09-12 | MIT (`LICENSE`) | CUDA (tile DSL) |
| megakernels | `7309cec801537b61fea3b50d7dfe454a6cde578e` | 2025-06-02 | MIT (`LICENSE`) | CUDA (persistent megakernels) |
| cuda-tile | `25732e3308abd43c0aa9007a7b3b012598bbcf15` | 2026-11-06 | Apache-2.0 w/ LLVM exceptions (`LICENSE.txt`) | CUDA Tile IR (MLIR dialect/compiler; no handwritten kernels; noted) |
| ascend-pytorch | `4e0f0de25b51cf67a29feeb80d18918a7088440b` | 2026-12-07 | Apache-2.0-style (`LICENSE`) | NPU/Ascend (ACLNN/ATB vendor primitives; noted) |
| xformers | `bad12945ea525f3f93cfac6cc3c043cceaaf1470` | 2026-11-26 | BSD-style (`LICENSE`) | CUDA/Triton |
| sageattention | `cd00653e84f8ad2e456c71d8ce1a915b13a960f3` | 2026-11-30 | Apache-2.0 (`LICENSE`) | CUDA (INT8/FP8 QK attention) |
| tensorrt-llm | `1cebe64b248006ae552b5647afd28d935dcc17ca` | 2026-12-07 | NVIDIA license mix (`LICENSE`) | CUDA (XQA cubins, FMHA v2 host wrappers; noted) |
| tensorflow | `9ba2fdcec7c9962ef4937b6ff5ecd360ffa13ecf` | 2026-11-30 | Apache-2.0 (`LICENSE`) | TFLite CL/OpenCL kernels catalogued in `kernels.md`; not excerpted here (not-checked) |
| Megatron-LM | `7f4f86c2d878cd7abb72f9de4350a07b039af803` | 2026-12-05 | NVIDIA (per-file; `LICENSE`) | Python-level fusions (noted) |
| linux | `292ac9b693fa0ccb541abb54c60a8507507ce364` | 2026-12-06 | GPL-2.0 (`COPYING`) | Accelerator driver (`drivers/accel/`; cross-ref `drivers.md`) |

**Tag legend.** `verified` = read in source at the named commit. `abridged` = excerpt shortened (boundaries marked). `not-checked` = family/backend combination not examined in this pass. `no-snippet-found` = searched, nothing source-present in the clones. `inferred` = conclusion drawn from source structure, not from a comment. `reported` = upstream comment/doc claim, not independently verified. `unverified` = seen but not cross-checked.


## Dense GEMM

Canonical family table: [`kernels.md` § Dense GEMM](kernels.md). The GEMM snippets below span CUDA (tcgen05 UMMA via DeepGEMM, CUDA-core quantized GEMM via llama.cpp, CUTLASS Blackwell host dispatch, Triton `tl.dot`), ROCm/HIP (vLLM WMMA RDNA3, PyTorch CK), SYCL (sycl-tla BMG, llama.cpp DPAS), Metal (llama.cpp, MLX), WebGPU, Vulkan, OpenCL, CPU/AMX, TPU (Pallas), and the vendor-delegating backends (DirectML, OpenVINO/oneDNN, Ascend/ACLNN, cuda-tile). Per README step 13, GEMM fields recorded per snippet: M/N/K + leading dims + transpose + A/B/C + epilogue + tensor-core/MFMA/DPAS/`tl.dot` + accumulation + tile + boundary.

### GEMM-1. DeepGEMM sm100 FP8/FP4 GEMM kernel entry + compile-time config (tcgen05 UMMA + TMA)

**Provenance:** deep-gemm @ `09e7d8e7` · `deep_gemm/include/deep_gemm/impls/sm100_fp8_fp4_gemm_1d1d.cuh` L38–L130 (`abridged`) · symbol: `sm100_fp8_fp4_gemm_1d1d_impl` · license MIT · language CUDA C++ (CUTLASS/CuTe) · backend CUDA (sm100/Blackwell) · status verified-source, abridged · claim supported: FP8×FP4 block-scaled GEMM exists in source.

This is the entry point of DeepGEMM's Blackwell (sm100) GEMM kernel, written against CUTLASS/CuTe primitives. The excerpt is the kernel signature plus the compile-time configuration block that fixes the tcgen05 (fifth-generation tensor core) MMA geometry: UMMA_M/UMMA_N/UMMA_K, shared-memory pack factors, scale-factor (SF) granularity, TMEM column layout, and epilogue staging. The signature takes TMA descriptors (`cute::TmaDescriptor tensor_map_a/b/sfa/sfb/cd`) as `__grid_constant__` parameters — global→shared memory is moved by the TMA engine, and the MMA accumulates in tensor memory (TMEM). The `1d1d` in the filename refers to the 1-D scale-factor layout for block-scaled operands. The mainloop body (scheduler index computation, TMA load pipeline, MMA issue) lives later in the same file (L231+; `not-checked` here).

```cuda
CUTLASS_GLOBAL void __launch_bounds__(kNumNonEpilogueThreads + kNumEpilogueThreads, 1)
sm100_fp8_fp4_gemm_1d1d_impl(int* grouped_layout,
                             uint32_t shape_m, uint32_t shape_n, uint32_t shape_k,
                             const __grid_constant__ EpilogueOperatorArgs epilogue_args,
                             const __grid_constant__ cute::TmaDescriptor tensor_map_a,
                             const __grid_constant__ cute::TmaDescriptor tensor_map_b,
                             const __grid_constant__ cute::TmaDescriptor tensor_map_sfa,
                             const __grid_constant__ cute::TmaDescriptor tensor_map_sfb,
                             const __grid_constant__ cute::TmaDescriptor tensor_map_cd) {
#if (defined(__CUDA_ARCH__) and (__CUDA_ARCH__ >= 1000)) or defined(__CLION_IDE__)
    using Barrier = cutlass::arch::ClusterTransactionBarrier;
    using Allocator = cute::conditional_t<kNumMulticast == 1, cute::TMEM::Allocator1Sm, cute::TMEM::Allocator2Sm>;

    // NOTES: an FP4xFP4 pair uses the dedicated MXF4 MMA (packed 4-bit operands, K-major only, UMMA_K=64);
    //        all other combinations use the MXF8F6F4 MMA (unpacked operands, UMMA_K=32)
    constexpr bool kIsMXF4 = cute::is_same_v<a_dtype_t, cutlass::float_e2m1_t> and
                             cute::is_same_v<b_dtype_t, cutlass::float_e2m1_t>;

    // C/D type: BF16 and FP32 are supported, with or without accumulation; FP8 C/D requires the
    // dynamically-scaled epilogue with per-32 UE8M0 SFD output, without accumulation
    constexpr bool kIsFP8Output = epilogue_operator_t::kIsFP8Output;
    DG_STATIC_ASSERT(kIsFP8Output ? (cute::is_same_v<cd_dtype_t, cutlass::float_e4m3_t> and
                                     (kGemmType == GemmType::Batched or is_k_grouped_contiguous(kGemmType)) and
                                     not kWithAccumulation) :
... [abridged: truncated at 24 lines of excerpt] ...
```

**Family fields:** M/N/K: runtime (shape_m/n/k args); leading dims: TMA descriptors built host-side; transpose: template `kMajorA/kMajorB` (MXF4 forces K-major); A/B/C: FP8/FP4 in, BF16/FP32/FP8 out; epilogue: block-scale application + store (variant with SwiGLU exists — see FUSE-4); tensor cores: tcgen05 UMMA; accumulation: FP32 in TMEM; tiling: BLOCK_M/N/K per config block; boundary: DG_STATIC_ASSERT contract.

**Annotations:**

- File L38 (excerpt L1): `CUTLASS_GLOBAL void __launch_bounds__(kNumNonEpilogueThreads + kNumEpilogueThreads, 1)` — warp-specialized launch: producer warps (TMA load + MMA issue) and epilogue threads; `__launch_bounds__(..., 1)` pins one CTA per SM.
- File L51–L54: the in-source note that an FP4×FP4 pair uses the dedicated MXF4 MMA (packed 4-bit operands, K-major only, UMMA_K=64) while other combinations use MXF8F6F4 (unpacked, UMMA_K=32) — this is the source-present evidence for FP4 support, not a name-based inference.
- File L65–L82: MMA config — `LAYOUT_AD_M = 128`, `UMMA_M = 128 * kNumMulticast`, `UMMA_K = kIsMXF4 ? 64 : 32`, static asserts on BLOCK_K divisibility and multicast (1 or 2). These constants are the tiling contract.
- File L88–L101: SF config — scale-factor block sizes aligned to 128, granularity 32 or 128, K-grouped (MoE) requires matching granularity; this is where grouped/MoE GEMM constraints enter.
- File L117–L129: TMEM column accounting — accumulator columns + SF columns overlapped into the 512-column TMEM space; the static asserts document the boundary conditions.
- Boundary: static asserts are the boundary documentation; runtime tile validity is handled by the scheduler in the un-excerpted mainloop (file L231+, `not-checked`).

### GEMM-2. llama.cpp CUDA quantized GEMM (`mul_mat_q`) with fused gate/up/GLU dispatch

**Provenance:** llama-cpp @ `713fee7f` · `ggml/src/ggml-cuda/mmq.cuh` L1024–L1095 (`abridged`) · symbol: `mul_mat_q` · license MIT · language CUDA C++ · backend CUDA (also compiled for HIP at build time via `ggml-hip/CMakeLists.txt` hipify) · status verified-source, abridged.

llama.cpp's workhorse quantized GEMM: one kernel computes `dst = op(A_quant @ B)` for many quantization types (Q4_0…Q8_0, K-quants, IQ-quants, NVFP4, F8_E4M3) selected by host-side template instantiation (`mmq.cuh` + `mmq-config-*.cuh` per architecture). The excerpt shows the kernel signature and the fusion-availability guard: when the graph dispatcher (`fusion.cu`) decides that a gate/up/GLU triple can be fused, the kernel takes `x_gate`, `glu_op`, `glu_limit`, and per-tile expert specs (`tile_spec`, `ids_dst`) so that MoE indexed GEMM (`MUL_MAT_ID`) and gated activation happen inside one launch. `TURING_MMA_AVAILABLE` selects the tensor-core (mma.sync) path on Turing+; otherwise CUDA-core DP4A/vector paths in `mmq-vec-dot.cuh` are used.

```cuda
static __global__ void mul_mat_q(
        const char * __restrict__ x, const char * __restrict__ x_gate, const int * __restrict__ y, const int32_t * __restrict__ ids_dst,
        const ggml_cuda_mm_id_tile_spec * __restrict__ tile_spec, float * __restrict__ dst, float * __restrict__ tmp_fixup,
        const float * __restrict__ y_scale, const ggml_glu_op glu_op, const float glu_limit,
        const float * __restrict__ x_scale, const float * __restrict__ gate_scale,
        const uint3 blocks_per_ne00, const int nrows_x, const int ncols_dst, const int stride_row_x, const int ncols_y, const int stride_col_dst,
        const uint3 channel_ratio, const uint3 nchannels_y, const int stride_channel_x, const int stride_channel_y, const int stride_channel_dst,
        const uint3 sample_ratio, const uint3 nsamples_y, const int stride_sample_x, const int stride_sample_y, const int stride_sample_dst,
        const uint3 ntj) {

#ifdef TURING_MMA_AVAILABLE
    constexpr bool fusion_available = true;
#else
    constexpr bool fusion_available = false;
#endif // TURING_MMA_AVAILABLE
#ifdef BLACKWELL_MMA_AVAILABLE
    constexpr bool native_fp4_available = true;
#else
    constexpr bool native_fp4_available = false;
#endif // BLACKWELL_MMA_AVAILABLE

    // Skip unused template specializations for faster compilation (the host only uses 4-bit src1 with native FP4):
    if (ggml_cuda_mmq_get_config(type, J, fallback, prec_src1).type == GGML_TYPE_COUNT ||
            (has_fusion && (!fusion_available || (prec_src1 == GGML_PREC_Q4 && !native_fp4_available)))) {
... [abridged: truncated at 24 lines of excerpt] ...
```

**Family fields:** M/N/K: runtime; leading dims: `stride_row_x`, `stride_col_dst`, `stride_*_y`; transpose: none (A row-major quantized, B column-tiled); A/B/C: quantized→FP32 acc→FP32/BF16 out; epilogue: optional GLU + scale; tensor cores: mma.sync on Turing+ (`TURING_MMA_AVAILABLE`), DP4A/vector otherwise; accumulation: FP32; tiling: J-tile per warp-group; boundary: col clamp + `ntj`.

**Annotations:**

- Signature (L1024–L1033): `x`/`x_gate` are quantized activations or weights (char*, block-quantized), `y`/`ids_dst` drive MoE row selection, `tile_spec` describes per-expert tile counts, `y_scale`/`x_scale`/`gate_scale` carry per-tensor or per-expert scales.
- `fusion_available` (L1035–): compile-time constant per instantiation; when true the kernel fuses GLU (`glu_op`) and MoE indexing — this is source fusion decided by the host dispatcher, not by kernel naming (see Fused kernels §FUSE-1).
- Accumulation: FP32 accumulators in registers; quantized blocks are dequantized on the fly in `mul_mat_q_process_tile` (`mmq.cuh` L938) using per-block scales (`dm`/`scales` fields of the block types in `ggml-quants.h`).
- Boundary: `col_low/col_high` clamp (tail of excerpt) handles N not divisible by the tile J; `ntj` carries the number of N-tiles.
- Not checked: exact mma instruction shape per arch (in `mmq-config-*.cuh`); MFMA/DP4A paths for RDNA/Pascal.

### GEMM-3. llama.cpp CUDA stream-K fixup kernel (split-K reduction for quantized GEMM)

**Provenance:** llama-cpp @ `713fee7f` · `ggml/src/ggml-cuda/mmq.cuh` L1323–L1360 (`abridged`) · symbol: `mul_mat_q_stream_k_fixup` · license MIT · language CUDA C++ · backend CUDA · status verified-source, abridged.

Stream-K GEMM splits the K dimension across CTAs to balance work when M·N does not fill the GPU; partial K-slices are written to a `tmp_fixup` buffer and a second kernel reduces them. This is the source-present fixup/reduction stage. The Vulkan backend has a parallel shader (`mul_mat_stream_k_fixup.comp`, excerpted in the Vulkan long-tail section), and Triton's persistent-matmul tutorial (GEMM-6) shows the same idea portably.

```cuda
static __global__ void mul_mat_q_stream_k_fixup(
        const int32_t * __restrict__ ids_dst, const ggml_cuda_mm_id_tile_spec * __restrict__ tile_spec, float * __restrict__ dst,
        float * __restrict__ tmp_last_tile, const uint3 blocks_per_ne00, const int nrows_x, const int ncols_dst,
        const int stride_col_dst, const uint3 nchannels_y, const int stride_channel_dst, const uint3 nsamples_y,
        const int stride_sample_dst, const uint3 ntj) {
    constexpr int warp_size       = ggml_cuda_get_physical_warp_size();
    constexpr int nwarps          = mul_mat_q_stream_k_fixup_nthreads<type, J, fallback, prec_src1>() / warp_size;
    constexpr int I               = ggml_cuda_mmq_get_I(type, J, fallback, prec_src1);
    constexpr int qk              = ggml_cuda_type_traits<type>::qk;
    constexpr int ITER_K          = ggml_cuda_mmq_get_K_vram(type, J, fallback, prec_src1);
    constexpr int blocks_per_iter = ITER_K / qk;

    float sum[J / nwarps] = {0.0f};
    const int i = blockIdx.y*warp_size + threadIdx.x;

    const int nti = (nrows_x + I - 1) / I;

    const int bidx0 = blockIdx.x;

    // kbc == k block continuous, current index in continuous ijk space.
    int kbc0      = int64_t(blockIdx.x)    *(nsamples_y.z*nchannels_y.z*ntj.z*nti*blocks_per_ne00.z) / gridDim.x;
    int kbc0_stop = int64_t(blockIdx.x + 1)*(nsamples_y.z*nchannels_y.z*ntj.z*nti*blocks_per_ne00.z) / gridDim.x;

    kbc0      -= fastmodulo(kbc0,      blocks_per_ne00) % blocks_per_iter;
... [abridged: truncated at 24 lines of excerpt] ...
```

**Family fields:** M/N/K: runtime; accumulation: FP32 fixup buffer; tiling: K-split; boundary: per-tile split flag.

**Annotations:**

- `tmp_fixup` buffer holds per-split partial sums; the fixup kernel accumulates them in FP32 and writes the final tile.
- Boundary: fixup only runs for tiles flagged as split; non-split tiles bypass it (host-side `mmq.cuh` L1608+ switch).
- Not checked: lock/flag protocol details (in `graph.cuh`/`common.cuh`).

### GEMM-4. CUTLASS Blackwell GEMM host dispatch (example 70)

**Provenance:** cutlass @ `3e81d0d4` · `examples/70_blackwell_gemm/70_blackwell_fp16_gemm.cu` L148, L397–L400 (`abridged`, host-side only) · symbol: `Gemm = cutlass::gemm::device::GemmUniversalAdapter<GemmKernel>` · license BSD-3-Clause · language CUDA C++ · backend CUDA · status verified-source; device kernel lives in `cutlass/include/cutlass/gemm/` (not excerpted here; `not-checked` for per-instruction detail).

CUTLASS examples are host-side drivers: they select a kernel type (e.g. `cutlass::gemm::kernel::GemmUniversal` with a sm100 collective mainloop), build `Arguments` (shapes, strides, epilogue fusion op), and call `gemm.initialize(...)` / `gemm.run()`. The actual tensor-core instruction stream is in the library headers (`include/cutlass/gemm/collective/`, `include/cutlass/epilogue/`), which are template-heavy; this atlas records the dispatch pattern rather than duplicating library internals. The epilogue fusion visitors (`include/cutlass/epilogue/fusion/`) are the vendor-primitive-fusion mechanism for bias/activation/residual on NVIDIA GPUs.

*No code block — see notes.*

**Family fields:** M/N/K: runtime via `options`; leading dims: `StrideA/B/C/D`; transpose: layout tags; epilogue: fusion visitors; tensor cores: selected by kernel type; accumulation: FP32; tiling: CollectiveMainloop tile shape; boundary: predicated tiles.

**Annotations:**

- L148: adapter type alias; L397/L400: initialize + run.
- Not checked: sm100 collective mainloop instruction sequence (library headers); epilogue visitor details are excerpted under FUSE-6 (sycl-tla Xe fork).

### GEMM-5. Triton portable matmul kernel (`triton_kernels` — `tl.dot` + MX format)

**Provenance:** triton @ `a75aa4e5` · `python/triton_kernels/triton_kernels/matmul_details/_matmul.py` L28–L120 (`abridged`) · symbol: `@triton.jit def _matmul_...` · license MIT · language Triton Python · backend Triton (portable GPU DSL; compiles to PTX/GCNA) · status verified-source, abridged.

OpenAI's `triton_kernels` package ships a production matmul used by OpenAI models. The kernel takes LHS/RHS in possibly-MX-scaled formats (the `stride_*_mx_*` arguments and `tl.assume` hints at the excerpt tail show per-row/per-block scale strides for microscaling formats), accumulates in FP32 via `tl.dot`, and supports fused activation + bias + optional split-K through the host-side `matmul()` (`matmul.py` L248). This is the canonical "Triton backend" GEMM snippet: one source, many GPUs (NVIDIA/AMD/Intel via each vendor's Triton backend).

```python
@triton.jit
def _compute_packed_n_w(N, W_N_DIVISOR: tl.constexpr, SWIZZLE_MX_VALUE: tl.constexpr):
    packed_n_w = tl.cdiv(N, W_N_DIVISOR)
    if SWIZZLE_MX_VALUE == "HOPPER_VALUE":
        packed_n_w = tl.cdiv(packed_n_w, 64) * 64
    return packed_n_w

_matmul_repr = make_matmul_repr("_matmul", [0, 1, 2])
@triton.jit(do_not_specialize=["TOKENS_PER_EXPT_FOR_ANNOTATION"],
            repr=_matmul_repr, launch_metadata=matmul_launch_metadata)
def _matmul(
             Y, YPtr, stride_y_k, stride_y_z, stride_y_m, stride_y_n,
             YExpectedScale, YActualScale, YChecksumScale,
             stride_y_mx_k, stride_y_mx_z, stride_y_mx_m, stride_y_mx_n,
             X, XPtr, stride_x_z, stride_x_m, stride_x_k, X_TRANSPOSE: tl.constexpr,
             XScale,
             XMxScale, stride_x_mx_z, stride_x_mx_m, stride_x_mx_k,
             XTensorScale, stride_x_tensor_scale_z, stride_x_tensor_scale_m,
             W, WPtr, stride_w_e, stride_w_k, stride_w_n, W_TRANSPOSE: tl.constexpr,
             WScale,
             WMxScale, stride_w_mx_e, stride_w_mx_k, stride_w_mx_n,
             WTensorScale, stride_w_tensor_scale_e, stride_w_tensor_scale_n,
             OutAcc, stride_acc_z, stride_acc_m, stride_acc_n,
             OutAccScale, Y_ACC_IS_Y: tl.constexpr,
... [abridged: truncated at 24 lines of excerpt] ...
```

**Family fields:** M/N/K: runtime; leading dims: stride args; transpose: handled by stride swaps (`get_swap_xw`); A/B/C: mixed (MX) → FP32 acc; epilogue: bias+activation fused host-side; tensor cores: `tl.dot`; accumulation: FP32; tiling: BLOCK_SIZE_M/N/K; boundary: masking on tail tiles.

**Annotations:**

- `tl.dot` is the tensor-core/MFMA abstraction; block shapes (BLOCK_SIZE_M/N/K) are chosen host-side per arch.
- MX scale strides (`stride_w_mx_*`) enable block-scaled (mxfp/nvfp4-style) operands without separate kernels.
- Host side (`matmul.py` L248 `matmul(...)`) selects precision config, fused activation (ReLU/GELU/SwiGLU via `swiglu.py`), and split-K; see MoE section for the grouped variant.
- Not checked: exact autotune configs per arch (host-side).

### GEMM-6. Triton persistent matmul tutorial (tile scheduling + TMA on Hopper/Blackwell)

**Provenance:** triton @ `a75aa4e5` · `python/tutorials/09-persistent-matmul.py` L114–L200 (`abridged`) · symbol: `@triton.jit(launch_metadata=_matmul_launch_metadata)` kernel · license MIT · language Triton Python · backend Triton · status verified-source, abridged.

The persistent-matmul tutorial demonstrates a single kernel launch that loops over output tiles (persistent CTAs) instead of one CTA per tile, with optional TMA descriptor loads and `tl.dot`. It is the portable counterpart of llama.cpp's stream-K fixup (GEMM-3) and DeepGEMM's persistent schedule (GEMM-1): same idea (fixed grid, tile loop, optional split-K reduction), expressed in Triton.

```python
@triton.jit(launch_metadata=_matmul_launch_metadata)
def matmul_kernel(a_ptr, b_ptr, c_ptr,  #
                  M, N, K,  #
                  stride_am, stride_ak,  #
                  stride_bk, stride_bn,  #
                  stride_cm, stride_cn,  #
                  BLOCK_SIZE_M: tl.constexpr,  #
                  BLOCK_SIZE_N: tl.constexpr,  #
                  BLOCK_SIZE_K: tl.constexpr,  #
                  GROUP_SIZE_M: tl.constexpr,  #
                  ):
    pid = tl.program_id(axis=0)
    num_pid_m = tl.cdiv(M, BLOCK_SIZE_M)
    num_pid_n = tl.cdiv(N, BLOCK_SIZE_N)
    num_pid_in_group = GROUP_SIZE_M * num_pid_n
    group_id = pid // num_pid_in_group
    first_pid_m = group_id * GROUP_SIZE_M
    group_size_m = min(num_pid_m - first_pid_m, GROUP_SIZE_M)
    pid_m = first_pid_m + (pid % group_size_m)
    pid_n = (pid % num_pid_in_group) // group_size_m

    start_m = pid_m * BLOCK_SIZE_M
    start_n = pid_n * BLOCK_SIZE_N

... [abridged: truncated at 24 lines of excerpt] ...
```

**Family fields:** M/N/K: runtime; tiling: BLOCK_SIZE_M/N/K + GROUP_SIZE_M; accumulation: FP32; boundary: masked tail tiles; tensor cores: `tl.dot`.

**Annotations:**

- Persistent grid: `NUM_SMS` programs each loop over tile ids; reduces launch/tail effects for small M.
- TMA path uses device-side descriptors when available (`tl._experimental_descriptor_load` family in newer Triton; tutorial shows the pattern).
- Not checked: exact descriptor API version drift across Triton releases.

### GEMM-7. sycl-tla BMG GEMM example (Intel Xe via CUTLASS-for-SYCL)

**Provenance:** sycl-tla @ `6274f15d` · `examples/00_bmg_gemm/00_bmg_gemm.cpp` L60–L130 (`abridged`, host-side) · symbol: `Gemm` type alias + `GemmUniversalAdapter` · license BSD-3-Clause · language SYCL C++ · backend SYCL (Intel Battle-Mage/Xe2) · status verified-source; device mainloop in `include/cutlass/gemm/collective/collective_mma.hpp` (not excerpted; `not-checked`).

sycl-tla is the Intel fork of CUTLASS that targets Intel GPUs through SYCL (findings.md #1, #13 document its BMG GEMM performance regression fix and the repo rebasing). The example drives a `GemmUniversalAdapter` the same way CUTLASS examples drive NVIDIA ones — proof that the CUTLASS programming model (collective mainloop + epilogue + tile scheduler) was ported to SYCL. The Xe epilogue fusion visitor (`include/cutlass/epilogue/fusion/xe_visitor.hpp`) is excerpted under FUSE-6; findings.md #6 records a register-spill fix in exactly that visitor, i.e. fusion hurting occupancy is a documented, source-tracked event here.

```cpp
    Call with `--help` for information about available options
*/

#include "cutlass/epilogue/collective/default_epilogue.hpp"
#include "cutlass/epilogue/collective/xe_epilogue.hpp"
#include "cutlass/epilogue/fusion/xe_callbacks.hpp"
#include "cutlass/gemm/device/gemm_universal.h"
#include "cutlass/gemm/device/gemm_universal_adapter.h"
#include "cutlass/gemm/collective/collective_mma.hpp"
#include "cutlass/util/GPU_Clock.hpp"

#include <cute/tensor.hpp>
#include <random>

#include "cutlass/util/command_line.h"
#include "cutlass/util/device_memory.h"
#include "cutlass/util/packed_stride.hpp"
#include "cutlass/util/reference/device/gemm_complex.h"
#include "cutlass/util/reference/device/tensor_compare.h"
#include "sycl_common.hpp"
#include "helper.h"

using namespace cute;

... [abridged: truncated at 24 lines of excerpt] ...
```

**Family fields:** M/N/K: runtime; transpose: layout tags; epilogue: Xe fusion visitors; tensor cores: DPAS via SYCL primitives; accumulation: FP32; tiling: collective tile; boundary: predicated tiles.

**Annotations:**

- Includes `cutlass/epilogue/collective/xe_epilogue.hpp` and `cutlass/epilogue/fusion/xe_callbacks.hpp` — the SYCL epilogue fusion path.
- Findings cross-ref: findings.md #1 (BMG GEMM perf regression, `examples/cute/tutorial/xe_gemm.cpp`), #6 (XeRowBroadcast/XeColBroadcast register spills in `xe_visitor.hpp`), #5 (epilogue double-rounding fix).
- Not checked: DPAS/SYCL tile instruction sequence (library headers).

### GEMM-8. llama.cpp SYCL quantized GEMM vec-dot (DPCC/dpct path)

**Provenance:** llama-cpp @ `713fee7f` · `ggml/src/ggml-sycl/mmq.cpp` L103–L185 (`abridged`) · symbol: `vec_dot_q4_0_q8_1_mul_mat` / `vec_dot_q4_1_q8_1_mul_mat` (`__dpct_inline__`) · license MIT · language SYCL (dpct-annotated C++) · backend SYCL (Intel/AMD via DPC++) · status verified-source, abridged.

The SYCL backend reuses the CUDA quantized-GEMM structure through dpct-annotated source (`__dpct_inline__`, `dpct::vectorized_binary<sycl::char4>` with `sub_sat()` — saturating signed byte arithmetic that maps to Intel DPAS / AMD V_DOT instructions). The vec-dot helpers compute the inner product between a quantized block and an FP32/quantized vector, the same mathematical core as the CUDA `mmq` path; the kernel launch and workgroup mapping live in `mmq.cpp`/`mmvq.cpp` host code (not excerpted).

```cpp
static __dpct_inline__ float vec_dot_q4_0_q8_1_mul_mat(
    const int *__restrict__ x_ql, const sycl::half2 *__restrict__ x_dm,
    const int *__restrict__ x_qh, const int *__restrict__ x_sc,
    const int *__restrict__ y_qs, const sycl::half2 *__restrict__ y_ds,
    const int &i, const int &j, const int &k) {
    (void)x_qh; (void)x_sc;

    const int kyqs = k % (QI8_1/2) + QI8_1 * (k / (QI8_1/2));
    const float * x_dmf = (const float *) x_dm;

    int u[2*VDR_Q4_0_Q8_1_MMQ];

#pragma unroll
    for (int l = 0; l < VDR_Q4_0_Q8_1_MMQ; ++l) {
        u[2*l+0] = y_qs[j * WARP_SIZE + (kyqs + l)         % WARP_SIZE];
        u[2*l+1] = y_qs[j * WARP_SIZE + (kyqs + l + QI4_0) % WARP_SIZE];
    }

    return vec_dot_q4_0_q8_1_impl<VDR_Q4_0_Q8_1_MMQ>
        (&x_ql[i * (WARP_SIZE + 1) + k], u, x_dmf[i * (WARP_SIZE/QI4_0) + i/QI4_0 + k/QI4_0],
         y_ds[j * (WARP_SIZE/QI8_1) + (2*k/QI8_1) % (WARP_SIZE/QI8_1)]);
}

template <int mmq_y>
... [abridged: truncated at 24 lines of excerpt] ...
```

**Family fields:** M/N/K: runtime; A/B: quantized blocks; accumulation: FP32; tensor cores: DPAS (via dpct lowering); tiling: same J-tile scheme as CUDA.

**Annotations:**

- `dpct::sub_sat()` on `sycl::char4` is the saturating add/sub that DP4A-style quantized dot products need on Intel hardware.
- Same block layouts as CUDA (`ggml-quants.h` shared), so quantization semantics match across backends.
- Not checked: workgroup-size selection per Intel GPU (host-side `mmq.cpp`).

### GEMM-9. vLLM ROCm WMMA quantized GEMM (RDNA3)

**Provenance:** vllm @ `81132543` · `csrc/rocm/q_gemm_rdna3_wmma.cu` L381–L450 (`abridged`) · symbol: `gemm_q4_wmma_kernel_16x16_1w` · license Apache-2.0 · language CUDA/HIP C++ · backend ROCm/HIP (RDNA3 WMMA) · status verified-source, abridged.

RDNA3 has no cuBLAS-equivalent for these quantized shapes, so vLLM ships hand-written WMMA kernels for Q4 GEMM on RDNA3 GPUs. The kernel name encodes the tile: 16×16 per warp, 1 warp per tile. This is the ROCm counterpart of the CUDA quantized-GEMM family; the MoE variant (`moe_q_gemm_rdna3.cu`, MoE section) and the WMMA decode-attention (`octave_decode_wmma_rdna3.cu`, attention section) follow the same pattern.

```cuda
__global__ void gemm_q4_wmma_kernel_16x16_1w(
    const T* __restrict__ a, const uint32_t* __restrict__ b_q,
    const uint32_t* __restrict__ b_qzeros, const T* __restrict__ b_scales,
    T* __restrict__ c, const int size_m, const int size_n, const int size_k,
    const int groups, const int zero_offset,
    // Deterministic split-K: non-null => each block stores its FP32 partial
    // to partials[(z*size_m + m)*size_n + n]; a separate pass then reduces
    // the z-slices in fixed order with a single low-precision rounding.
    float* __restrict__ partials) {
  using E = typename WmmaNative<T>::elem;
  using V16 = typename WmmaNative<T>::v16;

  const int m_tile = blockIdx.y * 16;
  const int n_tile = blockIdx.x * 16;
  if (m_tile >= size_m || n_tile >= size_n) return;

  const int lane = threadIdx.x;   // 0..31
  const int lane_lo = lane & 15;  // row index within fragment
  const int lane_hi = lane >> 4;  // 0 or 1

  v8fp32 c_acc = {0, 0, 0, 0, 0, 0, 0, 0};

  const int groupsize = size_k / groups;

... [abridged: truncated at 24 lines of excerpt] ...
```

**Family fields:** M/N/K: runtime; tile: 16×16/warp; A/B: Q4 quantized; accumulation: FP32; tensor cores: WMMA (RDNA3); boundary: arch-gated.

**Annotations:**

- WMMA (wavefront matrix instructions) on RDNA3 vs. mma.sync on NVIDIA — same mathematical tiling, different intrinsic family.
- L61/L343 comments in-file note non-RDNA3 devices fall through to empty stubs — the kernel is arch-gated at compile time.
- Not checked: exact WMMA instruction shapes (in-file macros).

### GEMM-10. PyTorch ROCm CK BF16 GEMM dispatch (Composable Kernel)

**Provenance:** pytorch @ `80de7d11` · `aten/src/ATen/native/hip/ck_gemm_bfloat16.hip` L1–L45 (`abridged`) · symbol: `dispatch_bfloat16_gemm` · license BSD-style · language HIP C++ · backend ROCm/HIP (CK) · status verified-source, abridged.

PyTorch on ROCm can route BF16 GEMM to AMD's Composable Kernel library instead of rocBLAS. The dispatch function checks tileability (`m % 256`, `n % 128`, `k % 64`) and pads when needed, then selects a CK kernel configuration. This is vendor-primitive delegation with a source-present dispatch layer: the CK kernels themselves live in the CK submodule (not vendored in this clone; `not-checked`).

```cuda
#undef __HIP_NO_HALF_CONVERSIONS__
#include <ATen/native/hip/ck_gemm.h>

#if defined(USE_ROCM_CK_GEMM)
#include <ATen/native/hip/ck_gemm_template.h>
#include <ck/utility/sequence.hpp>

template <ck::index_t... Is>
using S = ck::Sequence<Is...>;

namespace at::native {

bool dispatch_bfloat16_gemm(CUDABLAS_GEMM_ARGTYPES(at::BFloat16)) {
  // If any of the shapes can't be tiled, we must use padding.
  bool use_padding = ((m % 256 != 0) || (n % 128 != 0) || (k % 64 != 0));
  // Dispatch to best implementation.
  // TODO add more configurations. Optimize.
  bool transa_ = std::tolower(transa) != 'n';
  bool transb_ = std::tolower(transb) != 'n';

  if (use_padding) {
    if (m <= 128) {
      if(transa_ && transb_) {
         return gemm_impl<
... [abridged: truncated at 24 lines of excerpt] ...
```

**Family fields:** M/N/K: runtime; transpose: `transa/transb` flags; A/B/C: BF16; tensor cores: MFMA via CK; accumulation: FP32; tiling: CK tile config; boundary: padding for non-tileable shapes.

**Annotations:**

- `use_padding` decision (L17–L18) is the boundary handling: shapes not divisible by CK tile sizes get padded.
- Findings cross-ref: kernels.md cites pytorch commit `be6edbd6b5c` for the CK group-GEMM heuristic.
- Not checked: CK kernel internals (external submodule).

### GEMM-11. llama.cpp Metal quantized matmul (`kernel_mul_mm`)

**Provenance:** llama-cpp @ `713fee7f` · `ggml/src/ggml-metal/kernels/mul_mm.metal` L18–L100 (`abridged`) · symbol: `kernel_mul_mm` · license MIT · language Metal Shading Language · backend Metal (Apple) · status verified-source, abridged.

Apple Silicon GEMM for quantized weights: threadgroups compute tiles of the output, dequantizing Q4/Q5/Q6/Q8 blocks on the fly. The sibling `mul_mm_tensor.metal` (excerpted in the quantized-matvec section) uses the Apple GPU matrix core (MPS/tensor ops) path. Metal has no public tensor-core intrinsic equivalent to mma.sync in this source; the "tensor" variant keys off `simdgroup_matrix`-style ops where available.

```cpp
kernel void kernel_mul_mm(
        constant ggml_metal_kargs_mul_mm & args,
        device const char * src0,
        device const char * src1,
        device       char * dst,
        threadgroup  char * shmem [[threadgroup(0)]],
        uint3  tgpig[[threadgroup_position_in_grid]],
        ushort tiitg[[thread_index_in_threadgroup]],
        ushort sgitg[[simdgroup_index_in_threadgroup]]) {

    using S0_4x4 = typename value_type_4x4<S0>::type;
    using S0_8x8 = typename value_type_8x8<S0>::type;
    using S1_2x4 = typename value_type_2x4<S1>::type;
    using S1_8x8 = typename value_type_8x8<S1>::type;
    using T0_4x4 = typename value_type_4x4<T0>::type;
    using T1_2x4 = typename value_type_2x4<T1>::type;

    constexpr int NR0 = 64;
    constexpr int NR1 = 32;

    constexpr int NK  = 32;
    constexpr int NL0 = NK/16;
    constexpr int NL1 = NK/8;

... [abridged: truncated at 24 lines of excerpt] ...
```

**Family fields:** M/N/K: runtime; A/B: quantized; accumulation: FP32/FP16; tiling: threadgroup tile; boundary: bounds checks in kernel.

**Annotations:**

- `threadgroup char *shmem [[threadgroup(0)]]` — explicit threadgroup memory for weight tiles.
- Template parameter `ne20` (n_expert_used) at L236 shows MoE-indexed variant sharing the same kernel family.
- Not checked: simdgroup matrix intrinsic usage (in `mul_mm_tensor.metal`).

### GEMM-12. llama.cpp WebGPU register-tiled matmul (`mul_mat_reg_tile.wgsl`)

**Provenance:** llama-cpp @ `713fee7f` · `ggml/src/ggml-webgpu/wgsl-shaders/mul_mat_reg_tile.wgsl` L1–L80 (`abridged`) · symbol: `store_val`, `get_local_n` · license MIT · language WGSL · backend WebGPU · status verified-source, abridged.

The WebGPU backend keeps accumulators in registers (`array<array<f32, TILE_N>, TILE_M>`) per workgroup item and stores them at the end — a register-tiled GEMM portable across WebGPU implementations. The `.tmpl` template system (`mul_mat_decls.tmpl`) generates type-specialized variants; `mul_mat_subgroup_matrix.wgsl` is the subgroup-matrix (vendor-primitive) variant. kernels.md records both.

```wgsl
enable f16;

#define DECLARE_BYTE_LOADERS_SRC0

#ifdef SRC_OVERLAP
#define SRC0 merged_src
#define SRC1 merged_src
#endif
#include "common_decls.tmpl"
#include "mul_mat_decls.tmpl"

#ifdef VEC
fn store_val(acc: array<array<f32, TILE_N>, TILE_M>, tn: u32, tm: u32) -> vec4<f32> {
    return vec4<f32>(acc[tm][tn], acc[tm + 1][tn], acc[tm + 2][tn], acc[tm + 3][tn]);
}
#endif

#ifdef SCALAR
fn store_val(acc: array<array<f32, TILE_N>, TILE_M>, tn: u32, tm: u32) -> f32 {
    return acc[tm][tn];
}
#endif

struct MulMatParams {
... [abridged: truncated at 24 lines of excerpt] ...
```

**Family fields:** M/N/K: runtime; A/B: f32/quantized via templates; accumulation: f32 registers; tiling: register tile; boundary: bounds checks.

**Annotations:**

- `store_val` has two overloads (L13/L19) selected by compile-time flags — the template system emits the right one.
- Register tiling: each workgroup item owns a TILE_M×TILE_N register block.
- Not checked: subgroup-matrix variant details (`mul_mat_subgroup_matrix.wgsl`).

### GEMM-13. llama.cpp Vulkan quantized matvec + stream-K fixup (SPIR-V)

**Provenance:** llama-cpp @ `713fee7f` · `ggml/src/ggml-vulkan/vulkan-shaders/mul_mat_vec_q4_k.comp` L122–L134 + `mul_mat_stream_k_fixup.comp` L54–L86 + `mul_mat_vec_base.glsl` L1–L60 (`abridged`) · symbols: `void main()`, `calc_superblock` · license MIT · language SPIR-V GLSL · backend Vulkan · status verified-source, abridged.

The Vulkan backend expresses quantized matvec/matmul in GLSL compute shaders with `#include`-composed helper libraries (`mul_mat_vec_base.glsl`, `dequant_funcs.glsl`, `mul_mat_vec_iface.glsl`). `calc_superblock` shows the Q4_K superblock scale unpacking (packed 6-bit scales → FP) done per workgroup; `mul_mat_stream_k_fixup.comp` is the Vulkan twin of the CUDA stream-K fixup (GEMM-3). kernels.md records `mul_mat_stream_k_fixup.comp` under the Vulkan column.

```c
void main() {
    const uint first_row = NUM_ROWS * (gl_WorkGroupID.x + gl_NumWorkGroups.x * gl_WorkGroupID.z);

    // do NUM_ROWS at a time, unless there aren't enough remaining rows
    if (first_row + NUM_ROWS <= p.stride_d) {
        compute_outputs(first_row, NUM_ROWS);
    } else {
        if (first_row >= p.stride_d) {
            return;
        }
        compute_outputs(first_row, p.stride_d - first_row);
    }
}
```

**Family fields:** M/N/K: runtime; A/B: Q4_K/Q6_K blocks; accumulation: float; tiling: superblock + workgroup; boundary: `first_row`/`num_rows` guards.

**Annotations:**

- Scale unpacking: `scale_0_4_l/h` bit tricks convert packed scale bytes to FP32 — same math as the CUDA `dequantize.cuh` path.
- The `.comp` files are thin wrappers; the math lives in `.glsl` includes (`mul_mat_vec_base.glsl`, `dequant_funcs.glsl` — present in tree, not excerpted here; `not-checked` for full contents).
- Not checked: pipeline layout / specialization constant handling (host-side `ggml-vulkan.cpp`).

### GEMM-14. llama.cpp OpenCL cooperative-kernel quantized GEMM (DP4A path)

**Provenance:** llama-cpp @ `713fee7f` · `ggml/src/ggml-opencl/kernels/gemm_coopk_q4_k_q8_1_dp4a.cl` L106–L160 (`abridged`) · symbol: `kernel_gemm_coopk_q4_k_q8_1_dp4a` · license MIT · language OpenCL C · backend OpenCL · status verified-source, abridged.

OpenCL GEMM for Q4_K/Q6_K weights with an optional DP4A path (`_dp4a` suffix files; the non-DP4A variants use scalar/vector FMA). The "coopk" (cooperative kernel) family names the workgroup-cooperative tiling. kernels.md records `gemm_noshuffle_q4_k_f32.cl` and the coopk family under OpenCL.

```c
kernel void kernel_gemm_coopk_q4_k_q8_1_dp4a(
#ifdef COOPK_Q_BIN
    global const uint   * src0_q,     // eight consecutive K nibbles per uint, [k/8][m]
#else
    global const ushort * src0_q,     // four consecutive K nibbles per ushort, [k/4][m]
#endif
    global const uchar  * src0_s,     // packed 6-bit scales/mins, [k/256][12][m]
    global const half   * src0_d,     // super-block scales, [k/256][m]
    global const half   * src0_dm,    // super-block mins, [k/256][m]
    global const uint   * src1_qa,    // four signed activation bytes per uint, [n][k/4]
    global const half   * src1_da,    // activation scales, [n][k/32]
    global const half   * src1_sa,    // scaled activation sums, [n][k/32]
    global float * dst,
    ulong offsetd,
    int m,
    int n,
    int k,
    int n_no_padding,
    uchar mask_d6,
    uchar mask_d4,
    uchar mask_hi2
) {
    dst = (global float *)((global char *)dst + offsetd);

... [abridged: truncated at 24 lines of excerpt] ...
```

**Family fields:** M/N/K: runtime; A/B: Q4_K/Q6_K; accumulation: FP32/INT32 (DP4A); tiling: workgroup cooperative; boundary: bounds guards.

**Annotations:**

- DP4A suffix = integer dot-product instruction path where the OpenCL device supports it; otherwise FMA fallback (separate kernel files).
- Not checked: workgroup mapping host-side (`ggml-opencl.cpp`).

### GEMM-15. llama.cpp CPU AMX matmul (Intel AMX tile path)

**Provenance:** llama-cpp @ `713fee7f` · `ggml/src/ggml-cpu/amx/mmq.cpp` L159–L230 (`abridged`) · symbol: AMX tile config + kernel wrapper · license MIT · language C++ (AMX intrinsics) · backend CPU (Intel AMX) · status verified-source, abridged.

Intel AMX (Advanced Matrix Extensions) gives CPUs tile registers (2 MB TMEM per socket in server parts) driven by `ldtilecfg`/`tdpbssd`-style intrinsics. The comment at L194 documents the tiling contract: "Each `amx` kernel handles 4 blocks at a time: 2MB * 2NB, when m < 2 * BLOCK_M, unpack A". This is the CPU tensor-core analogue in the clone set; PyTorch CPU delegates to oneDNN/MKL (vendor, `not-checked` in this pass).

```cpp
// define amx tile config data structure
struct tile_config_t{
    uint8_t palette_id = 0;
    uint8_t start_row = 0;
    uint8_t reserved_0[14] = {0};
    uint16_t colsb[16] = {0};
    uint8_t rows[16] = {0};
};

// Notes: amx tile config
//
// Typically, TMUL calculates A and B of size 16 x 64 containing INT8 values,
// and accumulate the result to a 16 x 16 matrix C containing INT32 values,
//
// As many GGUF quantized types as `block_size` of 32, so a 16-16-32 config is used
// instead of the normally used 16-16-64 config.
//
//    Block A: {16, 32}, dtype = int8_t
//    Block B: {16, 32}, dtype = uint8_t/int8_t
//    Block C: {16, 16}, dtype = int32_t
//
// Block B needs to be prepacked to vnni format before feeding into  TMUL:
//    packed_B: from {n, k} to {k/vnni_blk, n, vnni_blck}, viewed in 2d, we get {8, 64}
//
... [abridged: truncated at 24 lines of excerpt] ...
```

**Family fields:** M/N/K: runtime; A/B: quantized→BF16/FP32; accumulation: FP32 in AMX tiles; tiling: BLOCK_M×2NB; boundary: unpack-A path for small m.

**Annotations:**

- Tile config data structure (L159+) describes AMX tile layout for the matmul.
- The 4-blocks-at-a-time comment is the source-present tiling contract.
- Not checked: KleidiAI path (`ggml-cpu/kleidiai/` vendored library).

### GEMM-16. JAX Pallas TPU matmul (MXU block matrix multiply)

**Provenance:** jax @ `64c594ab` · `jax/experimental/pallas/ops/tpu/matmul.py` L28–L46 (`abridged`) · symbol: `matmul_kernel` · license Apache-2.0 · language Python (Pallas/Mosaic) · backend TPU · status verified-source.

The TPU matmul op is a thin Pallas kernel around the MXU (matrix multiply unit) primitive: `pl.dot`-class operations on tile references with an FP32 accumulator tile. Unlike GPU backends there is no warp/tile scheduler in source — the TPU compiler (Mosaic/XLA) owns scheduling. This is the "TPU / XLA" column of kernels.md.

```python
def matmul_kernel(x_tile_ref, y_tile_ref, o_tile_ref, acc_ref):
  @pl.when(pl.program_id(2) == 0)
  def init():
    acc_ref[...] = jnp.zeros_like(acc_ref)

  acc_ref[...] = acc_ref[...] + jnp.dot(
      x_tile_ref[...],
      y_tile_ref[...],
      preferred_element_type=acc_ref.dtype,
  )
  # It is possible to make this conditional but in general this bundle packs
  # quite well for a simple matmul kernel
  o_tile_ref[...] = acc_ref[...].astype(o_tile_ref.dtype)


@functools.partial(
    jax.jit, static_argnames=["block_shape", "block_k", "debug", "out_dtype"]
)
def matmul(
```

**Family fields:** M/N/K: runtime; A/B/C: BF16→FP32 acc; tensor cores: MXU via `pl.dot`; tiling: compiler-managed; boundary: compiler padding.

**Annotations:**

- `acc_ref` is the FP32 accumulator tile; `x_tile_ref`/`y_tile_ref` are input tiles.
- Not checked: block size selection (host-side `matmul()` wrapper L46+).

### GEMM-17. TVM CUTLASS grouped-GEMM wrapper (sm90/sm100)

**Provenance:** tvm @ `5c101a6c` · `src/runtime/extra/contrib/cutlass/fp16_group_gemm_sm90.cu` L34–L66 (`abridged`) · symbol: `tvm_cutlass_group_gemm_impl<90>` · license Apache-2.0 · language CUDA C++ · backend CUDA · status verified-source, abridged.

TVM ships CUTLASS grouped-GEMM wrappers as runtime contrib ops (`refl::GlobalDef().def("cutlass.group_gemm", ...)`), i.e. the MoE grouped GEMM is delegated to CUTLASS kernels compiled into the TVM runtime. Same pattern as OpenVINO's JIT emitter (GEMM-18) and Ascend's ACLNN wrappers: vendor/library primitive delegation rather than handwritten kernels.

```cuda
template <typename ElementA, typename ElementB, typename ElementC>
struct CutlassGroupGemm<90, ElementA, ElementB, ElementC> {
  static void run(ElementA* A, ElementB* B, int64_t* indptr, uint8_t* workspace, int workspace_size,
                  int N, int K, int num_groups, float alpha, float beta, ElementC* C,
                  cudaStream_t stream) {
    cutlass_group_gemm_sm90<ElementA, ElementB, ElementC>(A, B, indptr, workspace, workspace_size,
                                                          N, K, num_groups, alpha, beta, C, stream);
  }
};

void tvm_cutlass_group_gemm_sm90(ffi::Tensor x, ffi::Tensor weight, ffi::Tensor indptr,
                                 ffi::Tensor workspace, ffi::Tensor out) {
  TVM_FFI_ICHECK(x.defined());
  TVM_FFI_ICHECK(x.IsContiguous());
  TVM_FFI_ICHECK(x.numel() == 0 || x.IsAligned(kAllocAlignment));
  TVM_FFI_ICHECK(weight.defined());
  TVM_FFI_ICHECK(weight.IsContiguous());
  TVM_FFI_ICHECK(weight.numel() == 0 || weight.IsAligned(kAllocAlignment));
  TVM_FFI_ICHECK(indptr.defined());
  TVM_FFI_ICHECK(indptr.IsContiguous());
  TVM_FFI_ICHECK(indptr.numel() == 0 || indptr.IsAligned(kAllocAlignment));
  TVM_FFI_ICHECK(workspace.defined());
  TVM_FFI_ICHECK(workspace.IsContiguous());
  TVM_FFI_ICHECK(workspace.numel() == 0 || workspace.IsAligned(kAllocAlignment));
... [abridged: truncated at 24 lines of excerpt] ...
```

**Family fields:** M/N/K: per-group via `indptr`; A/B/C: FP16/FP8; tensor cores: CUTLASS sm90/sm100; accumulation: FP32; tiling: CUTLASS collective; boundary: per-group ragged offsets.

**Annotations:**

- `indptr` carries group offsets — the ragged grouped-GEMM interface.
- Sibling files: `fp16_group_gemm_sm100.cu`, `fp8_gemm.cu` (not excerpted).
- Not checked: CUTLASS kernel selection per group size.

### GEMM-18. OpenVINO JIT GEMM emitter (AArch64/x86 codegen — compiler fusion, not a kernel)

**Provenance:** openvino @ `06bc815e` · `src/plugins/intel_cpu/src/emitters/snippets/aarch64/jit_gemm_emitter.cpp` L1–L60 (header/includes only; `abridged`) · symbol: `jit_gemm_emitter` · license Apache-2.0 · language C++ (JIT emitter) · backend CPU (AArch64/x86 via JIT) · status verified-source (emitter exists); emitted kernel code is generated at runtime (`not-checked`).

OpenVINO's CPU plugin does not ship handwritten GEMM kernels for every ISA; it JIT-emits them (JIT generator emits the actual instruction sequence at runtime) and delegates blocked GEMM to oneDNN/brgemm (`src/common/snippets/src/op/brgemm.cpp`, `fuse_transpose_brgemm.cpp` passes). This is compiler/JIT fusion infrastructure: the "kernel" is generated per shape/ISA. Recorded here so the CPU column is not misread as "no GEMM exists".

```cpp
// Copyright (C) 2018-2026 Intel Corporation
// SPDX-License-Identifier: Apache-2.0
//

#include "jit_gemm_emitter.hpp"

#include <cpu/aarch64/cpu_isa_traits.hpp>
#include <cpu/aarch64/jit_generator.hpp>
#include <cstddef>
#include <cstdint>
#include <memory>
#include <set>
#include <variant>
#include <vector>

#include "cache/multi_cache.h"
#include "emitters/snippets/aarch64/jit_binary_call_emitter.hpp"
#include "emitters/snippets/aarch64/kernel_executors/gemm.hpp"
#include "emitters/snippets/aarch64/utils.hpp"
#include "emitters/snippets/utils/utils.hpp"
#include "emitters/utils.hpp"
#include "openvino/core/node.hpp"
#include "openvino/core/type.hpp"
#include "openvino/core/type/element_type.hpp"
... [abridged: truncated at 24 lines of excerpt] ...
```

**Family fields:** M/N/K: runtime shapes drive codegen; A/B/C: delegated to oneDNN/brgemm or JIT-emitted; tensor cores: AMX/SVE via emitter; accumulation: oneDNN-defined; tiling: brgemm blocking; boundary: emitter predicates.

**Annotations:**

- Includes `jit_generator.hpp`, `kernel_executors/gemm.hpp` — the emitter builds GEMM call sequences.
- Cross-ref: `openvino/src/common/snippets/src/pass/fuse_transpose_brgemm.cpp` (graph-pass fusion; findings.md has OpenVINO rows).
- Not checked: emitted instruction sequences (runtime-generated).

### GEMM-19. DirectML / Ascend / cuda-tile / XPU — vendor & compiler delegation (no-snippet-found for handwritten kernels)

**Provenance:** directml @ `8700779f` (DxDispatch metacommand headers only — no `.cu/.cl/.comp/.metal/.wgsl` files found in clone; `no-snippet-found` for kernel source); ascend-pytorch @ `4e0f0de2` (ACLNN/ATB vendor-primitive wrappers, e.g. `fxrt/fxrt/src/ops/ascend/aclnn/aclnn_add_rms_norm_quant_v2.cpp` — excerpted under NORM-9); cuda-tile @ `25732e33` (MLIR dialect + compiler, no handwritten kernels — `no-snippet-found`); pytorch XPU `aten/src/ATen/native/xpu/GroupedBlas.cpp` (dispatch/checks only, kernels delegated to oneAPI — `not-checked`).

These four backends delegate tensor-core work to vendor runtimes (DirectML.dll metacommands, CANN ACLNN/ATB, NVIDIA cuda-tile compiler, Intel oneAPI/SYCL). No handwritten tensor kernels exist in the clones for them, so this atlas records `no-snippet-found` / `not-checked` rather than inventing snippets. The delegation layers themselves are source-present and excerpted where they carry fusion semantics (NORM-9, FUSE sections).

*No code block — see notes.*

**Family fields:** n/a — delegation layers; see per-backend notes in kernels.md.

**Annotations:**

- DirectML: `DxDispatch/src/dxdispatch/DirectMLHelpers/AbstractOperatorDesc.h` + `DmlGraphDeserialization.h` show the metacommand/graph abstraction (host-side).
- Ascend: ACLNN op wrappers call `aclnnAddRmsNormQuantV2` etc. — vendor-primitive fusion (see FUSE-7).
- cuda-tile: MLIR `cuda_tile` dialect (Apache-2.0 w/ LLVM exceptions); the "kernel" is IR; conformance tests exist (`test/coverage_test/`).
- XPU: `GroupedBlas.cpp` contains shape/scale checks (`_check_scales_fp8_rowwise`, `check_swizzle`) — dispatch layer, kernels external.


## Quantized matvec / quantized GEMM

Canonical rows: [`kernels.md` § Quantized mat-vec / matmul](kernels.md). FP8/FP4/INT8/INT4 + block scaling + packing + dequant-then-accumulate appear across CUDA, ROCm, SYCL, Metal, WebGPU, Vulkan, OpenCL, Triton, and CPU. Matvec (M=1 or few rows) and matmul (M>1) variants are separate source files in llama.cpp (`mmvq` vs `mmq`); the block formats live in the shared `ggml-quants.h`.

### QMM-1. llama.cpp CUDA quantized matvec (`mul_mat_vec_q`) — INT4/INT8 block dequant + FP32 accumulate

**Provenance:** llama-cpp @ `713fee7f` · `ggml/src/ggml-cuda/mmvq.cu` L706–L790 (`abridged`) · symbol: `mul_mat_vec_q` · license MIT · language CUDA C++ · backend CUDA (hipified for ROCm at build time) · status verified-source, abridged.

Decode-phase matvec: one row of quantized weights times a batch of activation vectors. Each warp/block reduces over K; quantized blocks are dequantized on the fly using per-block scales (`dm`/`scales`), accumulated in FP32. The MOE sibling `mul_mat_vec_q_moe` (L966) adds expert-id indexing. This is the canonical "quantized matvec" snippet; the matmul (M>1) counterpart is `mmq.cu`/`mmq.cuh` (GEMM-2).

```cuda
static __global__ void mul_mat_vec_q(
        const void * vx_ptr, const void * vy_ptr, const int32_t * ids_ptr, const ggml_cuda_mm_fusion_args_device fusion, float * dst_ptr,
        const uint32_t ncols_x, const uint3 nchannels_y, const uint32_t stride_row_x, const uint32_t stride_col_y,
        uint32_t stride_col_dst, const uint3 channel_ratio, const uint32_t stride_channel_x,
        const uint32_t stride_channel_y, const uint32_t stride_channel_dst, const uint3 sample_ratio,
        const uint32_t stride_sample_x, const uint32_t stride_sample_y, const uint32_t stride_sample_dst,
        const uint32_t ids_stride) {
    const void    * GGML_CUDA_RESTRICT vx  = vx_ptr;
    const void    * GGML_CUDA_RESTRICT vy  = vy_ptr;
    const int32_t * GGML_CUDA_RESTRICT ids = ids_ptr;
    float         * GGML_CUDA_RESTRICT dst = dst_ptr;

    constexpr int qk  = ggml_cuda_type_traits<type>::qk;
    constexpr int qi  = ggml_cuda_type_traits<type>::qi;
    constexpr int vdr = get_vdr_mmvq(type);
    constexpr mmvq_parameter_table_id table_id = get_device_table_id();
    constexpr int nwarps = calc_nwarps(type, ncols_dst, table_id, small_k, halve_iters);
    constexpr int rows_per_cuda_block = calc_rows_per_block(type, ncols_dst, table_id, small_k, nwarps);
    constexpr int warp_size = ggml_cuda_get_physical_warp_size();

    constexpr vec_dot_q_cuda_t vec_dot_q_cuda = get_vec_dot_q_cuda(type);

    const     int tid = warp_size*threadIdx.y + threadIdx.x;
    const     int row0 = rows_per_cuda_block*blockIdx.x;
... [abridged: truncated at 24 lines of excerpt] ...
```

**Family fields:** M: 1 (matvec); N/K: runtime; A: quantized weights (Q4_0..Q8_0, K-quants, IQ-quants); B: FP32 activations; accumulation: FP32; tiling: warp/block reduction over K; boundary: K-tail guards.

**Annotations:**

- Per-block scale fields (`dm`, `scales`) are read from the quantized block layout defined in `ggml-quants.h` (shared across backends).
- Accumulation is FP32; dequantization is fused into the reduction loop (no materialized FP16 weight copy).
- Not checked: exact warp reduction width per arch (template parameters).

### QMM-2. llama.cpp SYCL quantized matvec (`mmvq.cpp`) — DPAS/dpct path

**Provenance:** llama-cpp @ `713fee7f` · `ggml/src/ggml-sycl/mmvq.cpp` L1–L60 (header + includes; `abridged`) · symbol: file-level (kernel bodies in `mmvq.cpp`/`mmq.cpp`) · license MIT · language SYCL (dpct) · backend SYCL · status verified-source; body excerpted under GEMM-8 (vec-dot helpers).

The SYCL matvec mirrors the CUDA one through dpct-annotated source; the saturating byte arithmetic (`dpct::sub_sat`) maps to Intel DPAS / AMD V_DOT. Recorded here so the SYCL quantized-matvec row is source-backed rather than assumed from the CUDA file.

```cpp
#include "mmvq.hpp"

#include "ggml.h"
#include "common.hpp"
#include "element_wise.hpp"
#include "quants.hpp"
#include "vecdotq.hpp"

#ifdef GGML_SYCL_MMVQ_HAS_XMX
#    include "esimd.hpp"
#endif // GGML_SYCL_MMVQ_HAS_XMX

// vec_dot_q_sycl_t adapters for the IQ vec_dots that take their codebook tables as extra
// arguments: bind the constant tables here (as vec_dot_iq2_s_q8_1 / vec_dot_iq1_m_q8_1 already do
// internally) so they can be used as template arguments of mul_mat_vec_q_moe.
static __dpct_inline__ float vec_dot_iq2_xxs_q8_1_moe(const void * __restrict__ vbq,
                                                      const block_q8_1 * __restrict__ bq8_1,
                                                      const int & iqs) {
    return vec_dot_iq2_xxs_q8_1(vbq, bq8_1, iqs, iq2xxs_grid, ksigns_iq2xs, kmask_iq2xs);
}

static __dpct_inline__ float vec_dot_iq2_xs_q8_1_moe(const void * __restrict__ vbq,
                                                     const block_q8_1 * __restrict__ bq8_1,
                                                     const int & iqs) {
... [abridged: truncated at 24 lines of excerpt] ...
```

**Family fields:** As GEMM-8/QMM-1; DPAS accumulation path on Intel.

**Annotations:**

- Same block layouts as CUDA (`ggml-quants.h` shared) — quantization semantics match across backends.
- Not checked: workgroup mapping (host-side).

### QMM-3. llama.cpp Metal quantized matvec / matmul (`mul_mv.metal`, `mul_mv_mma.metal`)

**Provenance:** llama-cpp @ `713fee7f` · `ggml/src/ggml-metal/kernels/mul_mv.metal` L218–L305 + `mul_mv_mma.metal` L26–L100 (`abridged`) · symbols: templated `mul_mv` kernels · license MIT · language Metal · backend Metal (Apple) · status verified-source, abridged.

Apple Silicon quantized matvec: `mul_mv.metal` holds the CUDA-core-style path (templates over `block_q_type`, NR0 rows per threadgroup); `mul_mv_mma.metal` holds the matrix-core (simdgroup matrix) path. The template instantiation macros at the top of `quantized.metal` (`instantiate_simple`, `instantiate_qmm`) generate per-type/per-bit variants — the same instantiation pattern as the WebGPU `.tmpl` system.

```cpp
template<typename block_q_type, short NR0, typename args_t>
void mul_vec_q_n_f32_impl(
        args_t args,
        device const char * src0,
        device const char * src1,
        device       char * dst,
        threadgroup  char * shmem,
        uint3  tgpig,
        ushort tiisg,
        ushort sgitg) {
    const short NSG = FC_mul_mv_nsg;

    constexpr short NW = N_SIMDWIDTH;
    constexpr short NQ = 16;

    const int nb = args.ne00/QK4_0;

    const int r0 = (tgpig.x*NSG + sgitg)*NR0;
  //const int r0 =  tgpig.x*NR0;
    const int r1 =  tgpig.y;
    const int im =  tgpig.z;

    const uint i12 = im%FC_mul_mv_ne12;
    const uint i13 = im/FC_mul_mv_ne12;
... [abridged: truncated at 24 lines of excerpt] ...
```

**Family fields:** M: 1; A: quantized; accumulation: FP32/FP16; tiling: NR0 rows/threadgroup; boundary: bounds checks.

**Annotations:**

- `template<typename block_q_type, short NR0, typename args_t>` — NR0 rows per threadgroup is the matvec tiling knob.
- MMA variant uses simdgroup matrix ops where the Apple GPU exposes them.
- Not checked: full instantiation list (macro-generated).

### QMM-4. llama.cpp WebGPU quantized matvec (`mul_mat_vec.wgsl`)

**Provenance:** llama-cpp @ `713fee7f` · `ggml/src/ggml-webgpu/wgsl-shaders/mul_mat_vec.wgsl` L63–L130 (`abridged`) · symbols: `partial_index`, `main` · license MIT · language WGSL · backend WebGPU · status verified-source, abridged.

The WebGPU matvec uses the same block-quantized layouts; `partial_index` maps workgroup items to (row, k-slice) pairs. The `mul_mat_vec_q_acc.tmpl` template adds the accumulation variant. kernels.md records `mul_mat_vec.wgsl` under the WebGPU quantized row.

```wgsl
fn partial_index(row: u32, thread: u32) -> u32 {
    return row * WG_SIZE + thread;
}

@compute @workgroup_size(WG_SIZE)
fn main(
    @builtin(local_invocation_id) local_id: vec3<u32>,
    @builtin(workgroup_id) wg_id: vec3<u32>,
    @builtin(num_workgroups) num_wg: vec3<u32>
#ifdef USE_SUBGROUP_REDUCTION
  , @builtin(subgroup_id) subgroup_id: u32,
    @builtin(subgroup_invocation_id) subgroup_invocation_id: u32,
    @builtin(num_subgroups) num_subgroups: u32,
    @builtin(subgroup_size) subgroup_size: u32
#endif
) {
    let thread_id = local_id.x;

    let total_batches = params.bs02 * params.broadcast2 * params.bs03 * params.broadcast3;
    let wg_linear = wg_id.y * num_wg.x + wg_id.x;
    let output_groups = (params.m + OUTPUTS_PER_WG - 1u) / OUTPUTS_PER_WG;
    let batch_idx = wg_linear / output_groups;
    if (batch_idx >= total_batches) {
        return;
... [abridged: truncated at 24 lines of excerpt] ...
```

**Family fields:** M: 1; A: quantized; accumulation: f32; tiling: workgroup items over K; boundary: bounds checks.

**Annotations:**

- `partial_index(row, thread)` is the index mapping; accumulation template handles K-splitting.
- Not checked: full template matrix (`.tmpl` files).

### QMM-5. llama.cpp Vulkan quantized matvec (`mul_mat_vec_q4_k.comp` + Q4_K superblock unpack)

**Provenance:** llama-cpp @ `713fee7f` · `ggml/src/ggml-vulkan/vulkan-shaders/mul_mat_vec_q4_k.comp` L122–L134 (`abridged`) · symbol: `void main()` / `calc_superblock` · license MIT · language SPIR-V GLSL · backend Vulkan · status verified-source, abridged (see GEMM-13 for the superblock unpack).

Vulkan matvec for Q4_K: the `.comp` file is a thin wrapper; the math is in `mul_mat_vec_base.glsl` / `dequant_funcs.glsl` includes (present in tree, not excerpted — `not-checked`). The Q4_K superblock scale unpacking is shown in GEMM-13.

```c
void main() {
    const uint first_row = NUM_ROWS * (gl_WorkGroupID.x + gl_NumWorkGroups.x * gl_WorkGroupID.z);

    // do NUM_ROWS at a time, unless there aren't enough remaining rows
    if (first_row + NUM_ROWS <= p.stride_d) {
        compute_outputs(first_row, NUM_ROWS);
    } else {
        if (first_row >= p.stride_d) {
            return;
        }
        compute_outputs(first_row, p.stride_d - first_row);
    }
}
```

**Family fields:** As QMM-1; SPIR-V integer unpack for scales.

**Annotations:**

- Per-quant-type `.comp` files (`mul_mat_vec_q2_k.comp` … `mul_mat_vec_tq2_0.comp`) share the base include.
- Not checked: base include contents.

### QMM-6. llama.cpp OpenCL quantized GEMM/matvec (DP4A family)

**Provenance:** llama-cpp @ `713fee7f` · `ggml/src/ggml-opencl/kernels/gemm_coopk_q4_k_q8_1_dp4a.cl` L106–L160 (`abridged`) · symbol: `kernel_gemm_coopk_q4_k_q8_1_dp4a` · license MIT · language OpenCL C · backend OpenCL · status verified-source, abridged (see GEMM-14).

The OpenCL family names the accumulation path in the filename suffix: `_q8_1` (dequant to q8_1 then integer dot), `_dp4a` (integer DP4A instruction), `_f32` (FP32 FMA), `_coopmat` (cooperative matrix). This naming is source-present (filename + kernel symbol), not inferred.

```c
kernel void kernel_gemm_coopk_q4_k_q8_1_dp4a(
#ifdef COOPK_Q_BIN
    global const uint   * src0_q,     // eight consecutive K nibbles per uint, [k/8][m]
#else
    global const ushort * src0_q,     // four consecutive K nibbles per ushort, [k/4][m]
#endif
    global const uchar  * src0_s,     // packed 6-bit scales/mins, [k/256][12][m]
    global const half   * src0_d,     // super-block scales, [k/256][m]
    global const half   * src0_dm,    // super-block mins, [k/256][m]
    global const uint   * src1_qa,    // four signed activation bytes per uint, [n][k/4]
    global const half   * src1_da,    // activation scales, [n][k/32]
    global const half   * src1_sa,    // scaled activation sums, [n][k/32]
    global float * dst,
    ulong offsetd,
    int m,
    int n,
    int k,
    int n_no_padding,
    uchar mask_d6,
    uchar mask_d4,
    uchar mask_hi2
) {
    dst = (global float *)((global char *)dst + offsetd);

... [abridged: truncated at 24 lines of excerpt] ...
```

**Family fields:** As GEMM-14; DP4A integer accumulation variant.

**Annotations:**

- Filename suffix = accumulation path; verified by kernel symbol names.
- Not checked: per-device selection (host-side `ggml-opencl.cpp`).

### QMM-7. MLX Metal quantized load/unpack (`quantized.h` — bits 1..8 templates)

**Provenance:** mlx @ `85e9a4ea` · `mlx/backend/metal/kernels/quantized.h` L28–L90 (`abridged`) · symbol: `load_vector<T,U,values_per_thread,bits>` · license MIT · language Metal C++ headers · backend Metal (Apple) · status verified-source, abridged.

MLX supports 1/2/3/4/5/6/8-bit quantization with a template that unpacks packed bits into per-thread vectors and computes the group sum in one pass. The `bits == 2` branch shows the unpack arithmetic (`x[i+1]/4.0f`, `/16`, `/64` — base-4 digit expansion). The `.metal` instantiation files (`quantized.metal`, `fp_quantized.metal`) generate the kernel variants; the actual matvec/qmm kernels are in `steel/gemm/` (not excerpted — `not-checked`).

```cpp
template <typename T, typename U, int values_per_thread, int bits>
inline U load_vector(const device T* x, thread U* x_thread) {
  static_assert(
      bits == 1 || bits == 2 || bits == 3 || bits == 4 || bits == 5 ||
          bits == 6 || bits == 8,
      "Template undefined for bits not in {1, 2, 3, 4, 5, 6, 8}");

  U sum = 0;

  if (bits == 1) {
    for (int i = 0; i < values_per_thread; i += 8) {
      sum += x[i] + x[i + 1] + x[i + 2] + x[i + 3] + x[i + 4] + x[i + 5] +
          x[i + 6] + x[i + 7];
      x_thread[i] = x[i];
      x_thread[i + 1] = x[i + 1];
      x_thread[i + 2] = x[i + 2];
      x_thread[i + 3] = x[i + 3];
      x_thread[i + 4] = x[i + 4];
      x_thread[i + 5] = x[i + 5];
      x_thread[i + 6] = x[i + 6];
      x_thread[i + 7] = x[i + 7];
    }
  }

... [abridged: truncated at 24 lines of excerpt] ...
```

**Family fields:** A: 1–8-bit packed; group size + bits template parameters; accumulation: U (float) sum; packing: per-thread vectors.

**Annotations:**

- `static_assert(bits == 1 || ... || bits == 8)` documents the supported bit widths in source.
- The 2-bit unpack divides by 4/16/64 — base-4 expansion, source-visible.
- Not checked: steel GEMM kernel bodies (external template library).

### QMM-8. vLLM Triton FP8 QKV padded quantization (`qkv_padded_fp8_quant.py`)

**Provenance:** vllm @ `81132543` · `vllm/kernels/triton/qkv_padded_fp8_quant.py` L1–L60 (`abridged`) · symbol: Triton kernel(s) · license Apache-2.0 · language Triton Python · backend Triton (CUDA) · status verified-source, abridged.

A Triton kernel that quantizes QKV projections to FP8 with padding — the "quantize + GEMM input preparation" fusion point between the quantize family and GEMM. Recorded so the Triton quantized-GEMM row is source-backed.

```python
# SPDX-License-Identifier: Apache-2.0
# SPDX-FileCopyrightText: Copyright contributors to the vLLM project
"""Stride-aware FP8 quantization with head_dim padding for ViT attention.

Reads directly from non-contiguous QKV views using 3D strides and pads
head_dim to a multiple of 16 for cuDNN compatibility.
"""

import torch

from vllm.model_executor.layers.quantization.input_quant_fp8 import QuantFP8
from vllm.model_executor.layers.quantization.utils.quant_utils import (
    get_fp8_min_max,
)
from vllm.platforms import current_platform
from vllm.triton_utils import HAS_TRITON, tl, triton
from vllm.utils.math_utils import round_up

_FP8_MIN, _FP8_MAX = get_fp8_min_max()


@triton.jit
def _quantize_pad_fp8_kernel(
    x_ptr,
... [abridged: truncated at 24 lines of excerpt] ...
```

**Family fields:** dtype: FP8 (e4m3/e5m2 per config); padding for tensor-core alignment; accumulation: n/a (quantize stage).

**Annotations:**

- Not checked: full kernel body (file is short; excerpt covers the head).

### QMM-9. vLLM ROCm WMMA Q4 GEMM (RDNA3) — see GEMM-9

**Provenance:** vllm @ `81132543` · `csrc/rocm/q_gemm_rdna3_wmma.cu` (excerpted as GEMM-9) · status verified-source.

Cross-reference only: the ROCm WMMA quantized GEMM (GEMM-9) doubles as the quantized-GEMM row for ROCm; the MoE variant is MOE-7.

*No code block — see notes.*

**Family fields:** See GEMM-9.

**Annotations:**

- See GEMM-9 and MOE-7.


## Grouped / MoE GEMM

Canonical rows: [`kernels.md` § Grouped / MoE GEMM](kernels.md). Ragged expert dispatch, routing top-k, expert combine, and quantized MoE variants all appear. The routing/top-k kernels are excerpted under Top-k (§TOPK); the combine/reduction kernel under Long-tail (§LT-9).

### MOE-1. llama.cpp CUDA MoE-indexed GEMM (`mm_ids_helper`)

**Provenance:** llama-cpp @ `713fee7f` · `ggml/src/ggml-cuda/mmid.cu` L79–L160 (`abridged`) · symbol: `mm_ids_helper` · license MIT · language CUDA C++ · backend CUDA · status verified-source, abridged.

The MoE-indexed GEMM helper maps expert ids to tile ranges so that `MUL_MAT_ID` can compute per-expert GEMMs in one launch. The tile-spec machinery (`ggml_cuda_mm_id_tile_spec`, used by `mul_mat_q` in GEMM-2) is what lets the same kernel serve dense, MoE, and fused gate/up/GLU shapes.

```cuda
static __global__ void mm_ids_helper(
        const int32_t * __restrict__ ids,
        int32_t * __restrict__ ids_src1, int32_t * __restrict__ ids_dst, ggml_cuda_mm_id_tile_spec * __restrict__ tile_spec,
        const int n_tokens, const int n_expert_used_var, const int nchannels_y, const uint3 tile_width,
        const int si1, const int sis1, const bool write_inverse, const int ne_store) {
    constexpr int warp_size = ggml_cuda_get_physical_warp_size();
    const int n_expert_used = n_expert_used_template == 0 ? n_expert_used_var : n_expert_used_template;

    const int expert = blockIdx.x; // The expert this CUDA block handles.

    extern __shared__ char data_mm_ids_helper[];
    mm_ids_helper_store * store = (mm_ids_helper_store *) data_mm_ids_helper;

    int nex_prev   = 0; // Number of columns for experts with a lower index.
    int n_dumped   = 0; // Number of data values that have been dumped to output buffers.
    int it_compact = 0; // Running index for the compact slice of this expert.

    // Step 1:   Iterate over n_tokens, increment nex_prev to determine the output indices, fill up store.
    // Step 1.5: If the store does not have enough space to hold all values, iterate over the rest of the tokens just to increment nex_prev.
    // Step 2:   Dump the stored values using nex_prev to get the correct output indices.
    // Step 3:   If we were not able to process all values, resume at the index up to which we were able to dump the output and re-do.

    if constexpr (n_expert_used_template == 0) {
        // Generic implementation:
... [abridged: truncated at 24 lines of excerpt] ...
```

**Family fields:** M: per-expert ragged; dispatch: tile-spec indirection; accumulation: FP32; boundary: per-expert row counts.

**Annotations:**

- Tile-spec indirection is the ragged-dispatch mechanism: per-expert row counts become tile counts.
- Not checked: host-side tile-spec construction (`ggml-cuda.cu`).

### MOE-2. llama.cpp CUDA MoE top-k routing (`topk_moe_cuda`)

**Provenance:** llama-cpp @ `713fee7f` · `ggml/src/ggml-cuda/topk-moe.cu` L157–L235 (`abridged`) · symbol: `topk_moe_cuda` · license MIT · language CUDA C++ · backend CUDA · status verified-source, abridged.

MoE routing top-k: selects the top-k experts per token from router logits. The SYCL twin (`topk-moe.cpp`, §MOE-3) and the Vulkan shader (`topk_moe.comp`, present in tree) implement the same selection; the Triton `triton_kernels/topk.py` grouped-topk (§TOPK-4) is the portable analogue.

```cuda
__global__ void topk_moe_cuda(const float *         logits,
                              float *               weights,
                              int32_t *             ids,
                              float *               bias,
                              const int             n_rows,
                              const int             n_expert_used,
                              const float           clamp_val,
                              const float           scale_val,
                              const topk_moe_config config) {
    constexpr int warp_size = ggml_cuda_get_physical_warp_size();

#if defined(GGML_USE_MUSA)
    // MUSA: every warp of a partially filled block must reach the barrier below.
    const int row = MIN(blockIdx.x * blockDim.y + threadIdx.y, n_rows - 1);
#else
    const int row = blockIdx.x * blockDim.y + threadIdx.y;
#endif // defined(GGML_USE_MUSA)
    if (row >= n_rows) {
        return;
    }

    logits += n_experts * row;
    weights += n_expert_used * row;
    ids += n_experts * row;
... [abridged: truncated at 24 lines of excerpt] ...
```

**Family fields:** top-k per token; ragged expert counts; accumulation: n/a (selection).

**Annotations:**

- Routing top-k is a reduction/selection kernel; see §TOPK for the selection mechanics.
- Not checked: exact sort/radix strategy (in-file).

### MOE-3. llama.cpp SYCL MoE top-k routing (`topk-moe.cpp`)

**Provenance:** llama-cpp @ `713fee7f` · `ggml/src/ggml-sycl/topk-moe.cpp` L1–L80 (`abridged`) · symbol: file-level · license MIT · language SYCL · backend SYCL · status verified-source, abridged.

SYCL counterpart of MOE-2; same routing semantics, SYCL workgroup mapping.

```cpp
#include <cfloat>
#include <initializer_list>
#include <vector>

#include "ggml.h"
#include "ggml-impl.h"
#include "ggml-backend-impl.h"
#include "topk-moe.hpp"

// SYCL port of ggml-cuda/topk-moe.cu. The kernel is a translation of the CUDA no-bias, no-PDL
// path of topk_moe_cuda; the fusion-detection helpers below are ported near-verbatim from
// ggml-cuda.cu (pure graph / pointer inspection, backend-agnostic). Bias is not implemented here:
// if a routing bias is detected, the fusion is declined and the eager path runs unchanged.

struct ggml_sycl_topk_moe_args {
    bool sigmoid{};
    bool softmax{};
    bool delayed_softmax{};
    bool prob_bias{};
    bool norm{};
    bool scale{};
};

struct topk_moe_config {
... [abridged: truncated at 24 lines of excerpt] ...
```

**Family fields:** As MOE-2.

**Annotations:**

- Cross-ref MOE-2.

### MOE-4. vLLM CUDA grouped top-k fused routing kernel

**Provenance:** vllm @ `81132543` · `csrc/moe/grouped_topk_kernels.cu` L480–L560 (`abridged`) · symbols: `grouped_topk_fused_kernel`, `grouped_topk_fused_small_expert_count_kernel`, warp-level variants (L929, L1102) · license Apache-2.0 · language CUDA C++ · backend CUDA · status verified-source, abridged.

vLLM's fused MoE routing: grouped top-k over expert logits with fused sigmoid/softplus scoring variants (`topk_softplus_sqrt*.cu` siblings in the same directory are per-dtype instantiations). The `__launch_bounds__(BlockDim)` warp-level kernel (L929) and the `WarpTopKLaunchConfig` variant (L1102) show two launch configurations for different expert counts.

```cuda
__global__ void grouped_topk_fused_kernel(
    T* scores, float* topk_values, IdxT* topk_indices, BiasT const* bias,
    bool const* is_padding, int64_t const num_tokens, int64_t const num_experts,
    int64_t const n_group, int64_t const topk_group, int64_t const topk,
    bool renormalize, double routed_scaling_factor) {
  int32_t const token_id = static_cast<int32_t>(blockIdx.x);
  if (token_id >= num_tokens) {
    return;
  }

  int32_t const warp_id = threadIdx.x / WARP_SIZE;
  int32_t const lane_id = threadIdx.x % WARP_SIZE;

  int32_t const n_group_i32 = static_cast<int32_t>(n_group);
  int32_t const topk_group_i32 = static_cast<int32_t>(topk_group);
  int32_t const topk_i32 = static_cast<int32_t>(topk);
  int32_t const num_experts_i32 = static_cast<int32_t>(num_experts);

  int32_t const num_warps = blockDim.x / WARP_SIZE;
  if (warp_id >= n_group_i32 || num_warps < n_group_i32) {
    return;
  }

  int32_t const num_experts_per_group = num_experts_i32 / n_group_i32;
... [abridged: truncated at 24 lines of excerpt] ...
```

**Family fields:** top-k per token grouped by expert; scoring: sigmoid/softplus/sqrt variants; accumulation: FP32.

**Annotations:**

- Multiple launch configs in one file = shape-adaptive routing.
- The `topk_softplus_sqrt_*` family (10+ files) are dtype/instantiation variants — recorded in kernels.md, not individually excerpted.
- Not checked: per-config launch parameters (host-side).

### MOE-5. SGLang Triton fused MoE kernel (`fused_moe_kernel`)

**Provenance:** sglang @ `be59d565` · `python/sglang/kernels/ops/moe/fused_moe_triton_kernels.py` L313–L420 (`abridged`) · symbol: `@triton.jit def fused_moe_kernel` · license Apache-2.0 · language Triton Python · backend Triton (CUDA/ROCm) · status verified-source, abridged.

The canonical portable fused MoE GEMM: one Triton kernel computes, per output tile, the routed expert GEMM with fused activation (silu/relu) and, in the `A_OUTPUT_SLICES == 2` path, the gate/up split. The GPTQ/AWQ variant (`fused_moe_kernel_gptq_awq`, L84) adds weight dequantization. This is source fusion in Triton: routing is done host-side (block tables), the GEMM+activation is fused in-kernel.

```python
def fused_moe_kernel(
    # Pointers to matrices
    a_ptr,
    a_desc,
    b_ptr,
    b_desc,
    bias_ptr,
    c_ptr,
    a_scale_ptr,
    b_scale_ptr,
    topk_weights_ptr,
    sorted_token_ids_ptr,
    expert_ids_ptr,
    num_tokens_post_padded_ptr,
    add_mask_ptr,
    # Matrix dimensions
    N,
    K,
    EM,
    num_valid_tokens,
    # The stride variables represent how much to increase the ptr by when
    # moving by 1 element in a particular dimension. E.g. `stride_am` is
    # how much to increase `a_ptr` by to get the element one row down
    # (A has M rows).
... [abridged: truncated at 24 lines of excerpt] ...
```

**Family fields:** M: routed tokens per expert; ragged via block tables; A/B: FP16/BF16 or GPTQ-quantized; epilogue: silu/relu fused; accumulation: FP32; tiling: BLOCK_SIZE_M/N/K; boundary: masked tail tiles.

**Annotations:**

- `A_OUTPUT_SLICES == 2` branch = gate/up dual-slice path (fused GLU inside the GEMM).
- The GPTQ/AWQ sibling (L84) dequantizes weights inside the kernel.
- Not checked: autotune configs (host-side).

### MOE-6. Triton tutorial grouped GEMM (08-grouped-gemm)

**Provenance:** triton @ `a75aa4e5` · `python/tutorials/08-grouped-gemm.py` L93–L230 (`abridged`) · symbol: `@triton.jit` kernel(s) · license MIT · language Triton Python · backend Triton · status verified-source, abridged.

The official Triton tutorial for grouped GEMM (the MoE pattern): multiple independent GEMMs in one launch, indexed by group offsets. Educational but source-present; complements MOE-5 (production) and MOE-1 (llama.cpp).

```python
@triton.jit
def grouped_matmul_kernel(
    # device tensor of matrices pointers
    group_a_ptrs,
    group_b_ptrs,
    group_c_ptrs,
    # device tensor of gemm sizes. its shape is [group_size, 3]
    # dim 0 is group_size, dim 1 is the values of <M, N, K> of each gemm
    group_gemm_sizes,
    # device tensor of leading dimension sizes. its shape is [group_size, 3]
    # dim 0 is group_size, dim 1 is the values of <lda, ldb, ldc> of each gemm
    g_lds,
    # number of gemms
    group_size,
    # number of virtual SM
    NUM_SM: tl.constexpr,
    # tile sizes
    BLOCK_SIZE_M: tl.constexpr,
    BLOCK_SIZE_N: tl.constexpr,
    BLOCK_SIZE_K: tl.constexpr,
):
    tile_idx = tl.program_id(0)
    last_problem_end = 0
    for g in range(group_size):
... [abridged: truncated at 24 lines of excerpt] ...
```

**Family fields:** M: per-group; ragged via offsets; accumulation: FP32; tiling: BLOCK_SIZE_M/N/K; boundary: per-group masks.

**Annotations:**

- Group offsets index per-GEMM shapes; one launch serves all groups.
- Not checked: autotune configs.

### MOE-7. vLLM ROCm MoE Q4 GEMM (RDNA3)

**Provenance:** vllm @ `81132543` · `csrc/rocm/moe_q_gemm_rdna3.cu` L121–L200 (`abridged`) · symbol: `moe_gemm_q4_kernel_rdna3` (two definitions, L121/L478 — arch-gated) · license Apache-2.0 · language CUDA/HIP · backend ROCm/HIP (RDNA3) · status verified-source, abridged.

RDNA3 MoE quantized GEMM: WMMA-based Q4 expert GEMM, arch-gated like GEMM-9. The duplicate symbol at L478 reflects the arch-gating pattern (non-RDNA3 builds get stubs).

```cuda
__global__ void moe_gemm_q4_kernel_rdna3(
    const T* __restrict__ a,                  // [size_m, size_k] or [M*topk, K]
    T* __restrict__ c,                        // [M*topk, size_n] pre-zeroed
    const uint32_t* __restrict__ b_q_weight,  // [E, K/8, N] packed
    const T* __restrict__ b_scales,           // [E, groups, N]
    const uint32_t* __restrict__ b_qzeros,    // [E, groups, N/8] packed
    const float* __restrict__ topk_weights,   // [M*topk] or nullptr
    const int32_t* __restrict__ sorted_token_ids,
    const int32_t* __restrict__ expert_ids,
    const int32_t* __restrict__ num_tokens_post_padded,
    const int size_m,  // total tokens (original M, or M*topk for w2)
    const int size_n,  // output features per expert
    const int size_k,  // input features
    const int groups,  // K / group_size
    const int top_k,   // routing top-k (1 for w2 pass)
    // Per-expert strides (in elements, not bytes)
    const int expert_weight_stride,  // (K/8) * N
    const int expert_scales_stride,  // groups * N
    const int expert_zeros_stride,   // groups * (N/8)
    const bool mul_topk_weight,
    const int output_topk) {  // >0: reduce output by token_id/output_topk
  const int t = threadIdx.x;
  const int token_block = blockIdx.x;
  const int offset_n = blockIdx.y * BLOCK_KN_SIZE * 4;
... [abridged: truncated at 24 lines of excerpt] ...
```

**Family fields:** M: routed tokens; A: Q4; accumulation: FP32; tensor cores: WMMA (RDNA3); boundary: arch-gated.

**Annotations:**

- Two `moe_gemm_q4_kernel_rdna3` definitions = arch-gated compilation (see GEMM-9 L61/L343 comments).
- Not checked: WMMA intrinsic shapes.

### MOE-8. DeepGEMM sm100 FP8/FP4 mega-MoE inference kernel

**Provenance:** deep-gemm @ `09e7d8e7` · `deep_gemm/include/deep_gemm/impls/sm100_fp8_fp4_mega_moe_inference.cuh` L1–L60 (`abridged`) · symbol: file-level (kernel entry later in file) · license MIT · language CUDA C++ · backend CUDA (sm100) · status verified-source, abridged; kernel body `not-checked` (file is long).

DeepGEMM ships a dedicated mega-MoE inference kernel for Blackwell: FP8/FP4 grouped GEMM with the same tcgen05/TMA machinery as GEMM-1, specialized for the MoE inference shape (many small expert GEMMs). The `sm100_bf16_mega_moe_inference.cuh` sibling is the BF16 variant. Recorded so the CUDA mega-MoE row is source-backed.

```cuda
#pragma once

#include <cstdint>
#include <cutlass/arch/barrier.h>
#include <cutlass/arch/reg_reconfig.h>

#include <deep_gemm/common/math.cuh>
#include <deep_gemm/common/tma_copy.cuh>
#include <deep_gemm/common/utils.cuh>
#include <deep_gemm/comm/barrier.cuh>
#include <deep_gemm/layout/sym_buffer.cuh>
#include <deep_gemm/layout/mega_moe_inference.cuh>
#include <deep_gemm/mma/sm100.cuh>
#include <deep_gemm/scheduler/mega_moe/inference.cuh>
#include <deep_gemm/ptx/tcgen05.cuh>
#include <deep_gemm/ptx/tma.cuh>
#include <deep_gemm/ptx/math.cuh>
#include <deep_gemm/ptx/utils.cuh>

namespace deep_gemm {

template <
    uint32_t kNumMaxTokensPerRank,
    uint32_t kHidden, uint32_t kIntermediateHidden,
... [abridged: truncated at 24 lines of excerpt] ...
```

**Family fields:** M: per-expert ragged; A/B: FP8/FP4 block-scaled; accumulation: FP32 TMEM; tiling: persistent; boundary: grouped layout asserts.

**Annotations:**

- Same scheduler/index machinery as GEMM-1 (grouped layout args).
- Not checked: kernel body (file long; entry point later).

### MOE-9. llama.cpp OpenCL MoE quantized GEMM (`gemm_moe_q4_k_q8_1_dp4a.cl`)

**Provenance:** llama-cpp @ `713fee7f` · `ggml/src/ggml-opencl/kernels/gemm_moe_q4_k_q8_1_dp4a.cl` L59–L110 (`abridged`) · symbol: `kernel_gemm_moe_q4_k_q8_1_dp4a` · license MIT · language OpenCL C · backend OpenCL · status verified-source, abridged.

OpenCL MoE GEMM with the same filename-encoded accumulation path as QMM-6 (`_q8_1`, `_dp4a`, `_f32`, `_coopmat` suffixes; the `gemm_moe_*` family has 20+ files covering Q4_0..Q8_0, K-quants, MXFP4). kernels.md records this family under OpenCL.

```c
kernel void kernel_gemm_moe_q4_k_q8_1_dp4a(
        __read_only  image1d_buffer_t src0_q,   // q4_K weights (transposed, packed nibbles)
        __global     half *           src0_d,   // per-superblock scale
        __global     half *           src0_dm,  // per-superblock min
        __global     uchar *          src0_s,   // 6-bit scale/min codes
        __global     uint *           src1_qa,  // q8_1 activations: int8 quants (as uint, 4/elem)
        __global     half *           src1_da,  // q8_1 per-block scale  [tok_slot * ne00/32]
        __global     half *           src1_sa,  // q8_1 per-block sum*d  [tok_slot * ne00/32]
        __global     uint *           src2,     // post-router (orig out positions)
        __global     ushort *         src2_emap,// tile -> expert id
        __write_only image1d_buffer_t dst,
        __global     int *            total_tiles,
        uint ne00,
        uint ne01,
        int  is_ragged                          // 1: compute only real tokens per tile
) {
    const uint block_id_m = get_global_id(1); // m_tile
    const uint block_id_n = get_global_id(2); // n_tile

    if (block_id_n >= total_tiles[0]) {
        return;
    }

    const uint lid = get_local_id(0);          // 0..63, == this WI's output row in the M-tile
... [abridged: truncated at 24 lines of excerpt] ...
```

**Family fields:** As MOE-1/MOE-2; OpenCL DP4A/FMA accumulation variants.

**Annotations:**

- Filename suffix = accumulation path (source-present).
- Not checked: per-device selection.

### MOE-10. vLLM CUDA top-k + softmax MoE routing (`topk_softmax_kernels.cu`)

**Provenance:** vllm @ `81132543` · `csrc/moe/topk_softmax_kernels.cu` L165–L230 (`abridged`) · symbol: `moeTopK` (L165), `__launch_bounds__(TPB)` kernels (L80, L141) · license Apache-2.0 · language CUDA C++ · backend CUDA · status verified-source, abridged.

The classic vLLM MoE routing kernel: top-k over expert logits with fused softmax (the `moeTopK` kernel). The `topk_softplus_sqrt_*` family in the same directory are the newer scoring variants (MOE-4). Together they show routing evolved in source: sigmoid → softplus+sqrt → grouped fused.

```cuda
__launch_bounds__(TPB) __global__ void moeTopK(
    const float* inputs_after_softmax,
    const bool* finished,
    float* output,
    IndType* indices,
    int* source_rows,
    const int num_experts,
    const int k,
    const int start_expert,
    const int end_expert,
    const bool renormalize,
    const float* bias,
    const double routed_scaling_factor,
    const bool* is_padding)
{

    using cub_kvp = cub::KeyValuePair<int, float>;
    using BlockReduce = cub::BlockReduce<cub_kvp, TPB>;
    __shared__ typename BlockReduce::TempStorage tmpStorage;

    cub_kvp thread_kvp;
    cub::ArgMax arg_max;

    const int num_rows = gridDim.x;
... [abridged: truncated at 24 lines of excerpt] ...
```

**Family fields:** top-k per token; softmax/softplus scoring; accumulation: FP32.

**Annotations:**

- `moeTopK` is the legacy path; `grouped_topk_fused_kernel` (MOE-4) the newer one — both source-present.
- Not checked: which path is default per model (host-side dispatch).

### MOE-11. PyTorch XPU grouped GEMM dispatch (`GroupedBlas.cpp`) — delegation, no handwritten kernel

**Provenance:** pytorch @ `80de7d11` · `aten/src/ATen/native/xpu/GroupedBlas.cpp` L1–L40 (checks/dispatch; `abridged`) · symbols: `_check_scales_fp8_rowwise`, `_check_scales_blocked`, `check_swizzle` · license BSD-style · language C++ · backend XPU (Intel) · status verified-source (dispatch layer); kernels delegated to oneAPI/SYCL (`not-checked`).

PyTorch XPU grouped GEMM is a dispatch/check layer: FP8 rowwise vs blocked scale checks and swizzle validation, then delegation to the XPU backend (oneAPI). Recorded as `no-snippet-found` for a handwritten XPU grouped-GEMM kernel in this clone — the dispatch layer is the source-present evidence.

```cpp
#include <c10/core/Scalar.h>
#include <c10/core/ScalarType.h>
#include <c10/util/Exception.h>
#include <c10/util/SmallVector.h>
#include <c10/util/typeid.h>
#include <cstdint>
#define TORCH_ASSERT_ONLY_METHOD_OPERATORS
#include <ATen/Context.h>
#include <ATen/Dispatch.h>
#include <ATen/ExpandUtils.h>
#include <ATen/OpMathType.h>
#include <ATen/TensorUtils.h>
#include <ATen/core/Tensor.h>
#include <ATen/native/GroupedMMUtils.h>
#include <ATen/native/Resize.h>
#include <ATen/native/ScaledBlasUtils.h>
#include <ATen/native/mkldnn/xpu/detail/oneDNN.h>
#include <c10/util/MaybeOwned.h>

#ifndef AT_PER_OPERATOR_HEADERS
#include <ATen/Functions.h>
#include <ATen/NativeFunctions.h>
#else
#include <ATen/ops/_grouped_mm_native.h>
... [abridged: truncated at 24 lines of excerpt] ...
```

**Family fields:** M: per-group; A/B: FP8 rowwise/blocked scales; delegation: oneAPI/SYCL.

**Annotations:**

- Scale-format checks (`_check_scales_fp8_rowwise`, `_check_scales_blocked`) document the supported quantization layouts.
- Not checked: underlying XPU kernel library.

### MOE-12. TVM CUTLASS grouped GEMM — see GEMM-17

**Provenance:** tvm @ `5c101a6c` · `src/runtime/extra/contrib/cutlass/fp16_group_gemm_sm90.cu` (excerpted as GEMM-17) · status verified-source.

Cross-reference: the TVM grouped-GEMM wrapper (GEMM-17) is the MoE grouped-GEMM evidence for the TVM/CUTLASS path.

*No code block — see notes.*

**Family fields:** See GEMM-17.

**Annotations:**

- See GEMM-17.


## Attention — flash / prefill

Canonical rows: [`kernels.md` § Flash/prefill attention](kernels.md). Per README step 13, attention fields recorded per snippet: batch + heads + sequence + head dims + Q/K/V + KV cache + causal + mask + scaling + softmax + online accumulation + prefill + decode + paged + grouped. The flash-attention repo carries three generations (FA2 sm80 CUTLASS, FA3 sm90 warp-specialized, FA4 CuTe-DSL); llama.cpp carries CUDA/SYCL/Vulkan/OpenCL/Metal/WebGPU flash+vec attention; vLLM carries Octave (ROCm) + MLA; SGLang carries Triton sparse-MLA; JAX/Pallas carries TPU flash + paged attention.

### ATT-1. FlashAttention-2 forward kernel (sm80, `compute_attn_1rowblock`)

**Provenance:** flash-attention @ `373c36b3` · `csrc/flash_attn/src/flash_fwd_kernel.h` L56–L150 (`abridged`) · symbol: `compute_attn_1rowblock` · license BSD-3-Clause · language CUDA C++ (CUTLASS) · backend CUDA (sm80/Ampere) · status verified-source, abridged.

FA2's forward inner loop: one threadblock per (batch, head, M-tile). Q tile is loaded to shared memory/registers once; K/V tiles stream through with the online-softmax recurrence (running max `m_i`, running sum `l_i`, rescale of the accumulator `acc_o`). The template parameters (`Is_causal`, `Is_local`, `Is_softcap`, `Is_even_MN/K`) compile out masking and boundary checks per specialization. `Kernel_traits` fixes head-dim, tile sizes, and the MMA layout.

```cuda
template<typename Kernel_traits, bool Is_dropout, bool Is_causal, bool Is_local, bool Has_alibi, bool Is_even_MN, bool Is_even_K, bool Is_softcap, bool Return_softmax, typename Params>
inline __device__ void compute_attn_1rowblock(const Params &params, const int bidb, const int bidh, const int m_block) {

    using Element = typename Kernel_traits::Element;
    using ElementAccum = typename Kernel_traits::ElementAccum;
    using index_t = typename Kernel_traits::index_t;

    // Shared memory.
    extern __shared__ char smem_[];

    // The thread index.
    const int tidx = threadIdx.x;

    constexpr int kBlockM = Kernel_traits::kBlockM;
    constexpr int kBlockN = Kernel_traits::kBlockN;
    constexpr int kHeadDim = Kernel_traits::kHeadDim;
    constexpr int kNWarps = Kernel_traits::kNWarps;

#ifndef FLASHATTENTION_DISABLE_DROPOUT
    auto seed_offset = at::cuda::philox::unpack(*reinterpret_cast<at::PhiloxCudaState const*>(params.philox_args));
#else
    auto seed_offset = std::make_tuple(uint64_t(0), uint64_t(0));
#endif
    FLASH_NAMESPACE::Dropout dropout(std::get<0>(seed_offset), std::get<1>(seed_offset), params.p_dropout_in_uint8_t,
... [abridged: truncated at 24 lines of excerpt] ...
```

**Family fields:** batch/heads/seq: runtime (params); head dims: Kernel_traits (32/64/96/128/192/256 per instantiation file); Q/K/V: global→smem; KV cache: none in fwd (append_KV variant exists for decode); causal/mask: template bools; scaling: pre-softmax; softmax: online (m_i/l_i); accumulation: FP32 acc; prefill: this is the prefill path; decode: split-KV variant `compute_attn_1rowblock_splitkv` (L507).

**Annotations:**

- Online softmax: `m_i`/`l_i`/`acc_o` updated per K-tile with the rescale factor `exp(m_old - m_new)` — the source-present online accumulation.
- Template booleans compile causal/local/softcap/even specializations — no runtime branch for masking in the inner loop.
- Scaling: `scale` applied to QK product before softmax (params).
- Not checked: backward kernel (`flash_bwd_kernel.h`), launch template (`flash_fwd_launch_template.h`).

### ATT-2. FlashAttention-3 forward kernel (sm90 Hopper, warp-specialized + TMA + wgmma)

**Provenance:** flash-attention @ `373c36b3` · `hopper/flash_fwd_kernel_sm90.h` L27–L130 (`abridged`) · symbol: `FlashFwdKernel` collective mainloop · license BSD-3-Clause · language CUDA C++ (CUTLASS 3.x collective) · backend CUDA (sm90/Hopper) · status verified-source, abridged.

FA3 uses the CUTLASS 3.x warp-specialized collective pattern: producer warps issue TMA loads and wgmma (Hopper warp-group MMA), consumer warps do softmax/rescale, all synchronized with mbarriers. The scheduler loop (`get_initial_work`/`get_next_work`, visible at L328–L330 in the grep) is the persistent tile scheduler. This is the same collective architecture as CUTLASS GEMM (GEMM-4) applied to attention.

```cuda
template <class CollectiveMainloop_, class CollectiveEpilogue_, class TileScheduler_>
class FlashAttnFwdSm90 {

public:

    // Type Aliases
    using CollectiveMainloop = CollectiveMainloop_;
    using CollectiveEpilogue = CollectiveEpilogue_;
    static constexpr bool Is_causal = CollectiveMainloop::Is_causal;
    static constexpr bool Is_local = CollectiveMainloop::Is_local;
    static_assert(CollectiveMainloop::Varlen == CollectiveEpilogue::Varlen);
    static constexpr bool Has_softcap = CollectiveMainloop::Has_softcap;
    static constexpr bool Varlen = CollectiveMainloop::Varlen;
    static constexpr bool Split = CollectiveMainloop::Split;
    static constexpr bool Is_FP8 = CollectiveMainloop::Is_FP8;
    static constexpr bool Transpose_V = CollectiveMainloop::Transpose_V;
    static constexpr bool AppendKV = CollectiveMainloop::AppendKV;
    static constexpr bool HasQv = CollectiveMainloop::HasQv;
    static constexpr bool Use_TMA_Q = CollectiveMainloop::Use_TMA_Q;
    static constexpr bool Use_TMA_KV = CollectiveMainloop::Use_TMA_KV;
    static constexpr bool Use_TMA_O = CollectiveEpilogue::Use_TMA_O;
    static constexpr bool PackGQA = CollectiveMainloop::PackGQA;
    static constexpr int NumProducerThreads = CollectiveMainloop::NumProducerThreads;
    static constexpr bool SameHeadDim = CollectiveMainloop::SameHeadDim;
... [abridged: truncated at 24 lines of excerpt] ...
```

**Family fields:** As ATT-1 plus: tensor cores = wgmma; TMA loads; mbarrier sync; persistent scheduler; head dims via instantiations (`generate_kernels.py`).

**Annotations:**

- Warp specialization: `SingleProducerWarp` flag selects whether one warp produces (TMA+MMA) — visible in the scheduler loop condition.
- TMA descriptors + mbarrier synchronization replace FA2's manual cp.async.
- wgmma (warp-group MMA) is the Hopper tensor-core path; accumulation in FP32 registers/TMEM.
- Not checked: epilogue (`epilogue_fwd.hpp`), combine kernel (`flash_fwd_combine.cu`), launch templates.

### ATT-3. FlashAttention-4 CuTe-DSL forward (sm100, Python CuTe DSL)

**Provenance:** flash-attention @ `373c36b3` · `flash_attn/cute/flash_fwd_sm100.py` (class `FlashAttentionForwardSm100`, `@cute.jit` at L471; file not excerpted — `not-checked` for body) · license BSD-3-Clause · language Python (CuTe DSL) · backend CUDA (sm100/Blackwell) · status verified-source (file exists); body not excerpted here.

FA4 expresses the Blackwell forward attention in the CuTe Python DSL (`flash_attn/cute/flash_fwd_sm100.py`, `flash_fwd_sm90.py`, `flash_fwd_sm120.py`, MLA variants `flash_fwd_mla_*_sm100.py`). The DSL compiles to the same tcgen05/TMA machinery as DeepGEMM (GEMM-1). Recorded as `not-checked` for body detail to avoid duplicating the GEMM-1 mechanism; the file inventory itself is the source-present evidence that FA4 exists in three arch flavors (sm90/sm100/sm120) plus MLA.

*No code block — see notes.*

**Family fields:** See GEMM-1 for the sm100 tcgen05/TMA mechanism; MLA variants under §MLA.

**Annotations:**

- File inventory (`flash_fwd_sm90.py`, `flash_fwd_sm100.py`, `flash_fwd_sm120.py`, `flash_fwd_mla_1cta_sm100.py`, `flash_fwd_mla_1cta_kb64_sm100.py`, `flash_fwd_mla_sm100.py`) is the evidence.
- Not checked: DSL body (tcgen05 instruction sequence).

### ATT-4. llama.cpp CUDA flash attention (`fattn-vec.cuh` / `fattn-common.cuh`)

**Provenance:** llama-cpp @ `713fee7f` · `ggml/src/ggml-cuda/fattn-vec.cuh` L21–L110 + `fattn-common.cuh` L118–L180 (`abridged`) · symbols: `flash_attn_ext_vec`, templated `flash_attn_ext_f16` · license MIT · language CUDA C++ · backend CUDA (hipified for ROCm) · status verified-source, abridged.

llama.cpp's flash attention: `fattn-vec.cuh` holds the vec (decode-style, one query row against many KV) kernel; `fattn-common.cuh` holds the templated prefill kernels (`template<int D, int nthreads>` at L118+). The `flash_attn_ext` naming is the source-present symbol family; `fattn.cu` (L13) additionally has `flash_attn_mask_to_sparse_indices` for sparse masking (see §SPARSE). kernels.md records `fattn.cu`/`fattn-tile.cu` under CUDA flash attention.

```cuda
static __global__ void flash_attn_ext_vec(
        const float2 * Q_ptr,
        const char   * K_ptr,
        const char   * V_ptr,
        const half   * mask_ptr,
        const float * sinks_ptr,
        const int   * KV_max_ptr,
        const int   * KV_rows_ptr,
        float       * dst_ptr,
        float2      * dst_meta_ptr,
        const float scale,
        const float max_bias,
        const float m0,
        const float m1,
        const uint32_t n_head_log2,
        const float logit_softcap,
        const int32_t ne00, const uint3   ne01, const int32_t ne02, const int32_t ne03,
                            const int32_t s01,  const int32_t s02,  const int32_t s03,
        const int32_t ne10, const int32_t ne11, const int32_t ne12, const int32_t ne13,
                            const int32_t s11,  const int32_t s12,  const int64_t s13,
                            const int32_t s21,  const int32_t s22,  const int64_t s23,
                            const int32_t ne31, const int32_t ne32, const int32_t ne33,
                            const int32_t s31,  const int64_t s32,  const int64_t s33,
        const fattn_bias_indexed bias) {
... [abridged: truncated at 24 lines of excerpt] ...
```

**Family fields:** batch/heads/seq: runtime; head dims: template D; Q/K/V: global; KV cache: via graph; causal/mask: mask params + sparse indices; scaling: params; softmax: online; prefill: fattn-common templates; decode: fattn-vec.

**Annotations:**

- `flash_attn_ext_vec` is the decode/vec path: one query row, online softmax over KV blocks.
- Templated `D` (head dim) and `nthreads` in `fattn-common.cuh` = compile-time head-dim specialization.
- Online accumulation present (same m_i/l_i recurrence as FA2).
- Not checked: `fattn-tile.cu` (tile path), `fattn-mma-f16.cuh` (MMA path).

### ATT-5. llama.cpp SYCL flash attention (DPAS path, `fattn-dpas.cpp`)

**Provenance:** llama-cpp @ `713fee7f` · `ggml/src/ggml-sycl/fattn-dpas.cpp` L205–L280 (`abridged`) · symbol: `fattn_dpas_kernel` · license MIT · language SYCL (dpct) · backend SYCL · status verified-source, abridged.

The SYCL flash attention has three paths in-tree: `fattn-dpas.cpp` (DPAS matrix path), `fattn-tile.cpp` (subgroup tile path, 59 lines), `fattn-onednn.cpp` (oneDNN delegation), plus `fattn-sparse.cpp` (sparse, §SPARSE). The DPAS path uses Intel matrix extensions; the launch uses `sycl::nd_range<3>` (visible at L233). findings.md documents SYCL FMHA work (LSE output #3, remainder mask #11).

```cpp
static void fattn_dpas_kernel(const fa_dpas_params p, const int nkvh, const int ne03, dpct::queue_ptr stream) {
    constexpr int RMAX  = 16 * NR16;
    constexpr int RTMAX = RMAX / 8;                         // 8-row tiles in Q.K
    constexpr int TK    = 16 * KG;                          // keys per tile
    static_assert(QK4_0 == QK8_0, "q4_0 and q8_0 blocks hold the same number of dims");
    constexpr int BB    = Q8 ? (int) sizeof(block_q8_0) : (int) sizeof(block_q4_0); // bytes per block
    constexpr int NQ    = (BB - 2) / 4;                     // quant dwords per block
    constexpr int NB    = D / QK4_0;                        // blocks per row
    constexpr int DPS   = D <= 128 ? 8 : D <= 256 ? 16 : 32; // head dims per sub-group in P.V, inside one 32-dim block
    constexpr int NPV   = D / DPS;                          // sub-groups doing P.V, the rest only reach its barrier
    constexpr bool ALLPV = NPV == FA_DPAS_NSG;              // every sub-group does P.V: no runtime check in the loops
    constexpr int XT    = DPS / 8;                          // 8-dim tiles per sub-group in P.V
    constexpr int PS    = TK + 16;                          // f16 row stride of P
    constexpr int RW    = NB * BB / 4;                      // dwords per row
    constexpr bool ODD  = (NB * BB) % 4 != 0;               // odd block count: rows may start 2 bytes into a dword
    constexpr int SW    = RW + 1;                           // odd SLM row stride: no bank conflicts for lane = key
    static_assert(D % QK4_0 == 0 && D % DPS == 0 && NPV <= FA_DPAS_NSG && QK4_0 % DPS == 0, "unsupported head size");
    static_assert(ST != 1 || RW % 4 == 0, "16-byte staging needs rows of 16-byte multiples");

    stream->submit([&](sycl::handler & cgh) {
        sycl::local_accessor<fa_dpas_short8, 1> sQ8(sycl::range<1>(RTMAX * NB * 16), cgh); // Q s8 [tile][block][lane]
        sycl::local_accessor<fa_dpas_float8, 1> sDQ(sycl::range<1>(RTMAX * NB), cgh);      // Q scales [tile][block]
        sycl::local_accessor<float, 1>          sS(sycl::range<1>(RMAX * TK), cgh);        // S [row][key]
        sycl::local_accessor<fa_dpas_int8, 1>   sP(sycl::range<1>(RMAX * PS / 16), cgh);   // P f16 [row][key]
... [abridged: truncated at 24 lines of excerpt] ...
```

**Family fields:** As ATT-4; DPAS accumulation; nd_range launch.

**Annotations:**

- `sycl::nd_range<3>(...)` launch (L233) maps (Q rows, KV heads, split) to workgroups.
- Three coexisting paths (DPAS/tile/oneDNN) = backend choice, not inferred.
- Cross-ref findings.md #3 (LSE output for softmax recombination), #11 (remainder mask fix).

### ATT-6. vLLM Octave ROCm prefill attention (CDNA MFMA)

**Provenance:** vllm @ `81132543` · `csrc/attention/octave_prefill_cdna.cu` L118–L200 (`abridged`) · symbol: `prefix_attn` · license Apache-2.0 · language CUDA/HIP · backend ROCm/HIP (CDNA MFMA) · status verified-source, abridged.

The "Octave" attention family is vLLM's hand-written ROCm attention: `octave_prefill_cdna.cu` (MFMA prefill), `octave_prefill_rdna3.cu` (WMMA prefill), `octave_decode_mfma_cdna.cu` / `octave_decode_wmma_rdna3.cu` (decode, §DEC), plus `octave_rdna4/` directory. This is the ROCm counterpart of the CUDA flash-attention kernels: same mathematical tiling, MFMA/WMMA instead of mma.sync/wgmma.

```cuda
__global__ __launch_bounds__(NT1) void prefix_attn(
    const __half* __restrict__ q, const uint8_t* __restrict__ cache,
    const int* __restrict__ block_table, const int* __restrict__ cu_seqlens_q,
    const int* __restrict__ seq_lens, float* __restrict__ ws, float sm_scale,
    int num_q_heads, int num_kv_heads, int block_size, int max_blocks,
    int num_splits, int total_q_tokens, int64_t sq_tok, int64_t sq_head,
    int64_t scb, int64_t sch, int64_t sct) {
  #ifndef OCTAVE_CDNA_STUB
  using F = Format<VB, KC>;
  const int seq = blockIdx.x, kvh = blockIdx.y;
  const int rowtile = blockIdx.z / num_splits, split = blockIdx.z % num_splits;
  const int tid = threadIdx.x;
  const int w = tid >> 6, lane = tid & 63;
  const int col = lane & 15, gq = lane >> 4;
  const int hpk = num_q_heads / num_kv_heads;

  const int q0 = cu_seqlens_q[seq];
  const int qlen = cu_seqlens_q[seq + 1] - q0;
  int ctx = seq_lens[seq] - qlen;
  ctx = max(0, min(ctx, max_blocks * block_size));
  const int nqv = qlen * hpk;
  if (rowtile * QB1 >= nqv) return;

  const int used = used_splits(ctx, num_splits);
... [abridged: truncated at 24 lines of excerpt] ...
```

**Family fields:** As ATT-1; tensor cores = MFMA (CDNA) / WMMA (RDNA3); online softmax present.

**Annotations:**

- `__launch_bounds__(NT1)` + MFMA intrinsics = CDNA matrix-core path.
- RDNA3 variant uses WMMA (GEMM-9 family); RDNA4 directory exists (not excerpted).
- Not checked: decode variants (excerpted as DEC-1), RDNA4.

### ATT-7. Triton tutorial fused attention (06-fused-attention)

**Provenance:** triton @ `a75aa4e5` · `python/tutorials/06-fused-attention.py` L47–L165 (`abridged`) · symbol: `@triton.jit` attention kernel · license MIT · language Triton Python · backend Triton · status verified-source, abridged.

The official Triton fused-attention tutorial: the canonical portable flash-attention in ~100 lines of Triton (online softmax, causal mask, block pointers). It is the reference implementation against which vendor kernels are conceptually compared; SGLang/vLLM ship production Triton attention variants (e.g. `sglang/.../flash_attention_v4.py`, `vllm/.../triton/`).

```python
@triton.jit
def _attn_fwd_inner(acc, l_i, m_i, q,  #
                    desc_k, desc_v,  #
                    off_hz, dtype: tl.constexpr, start_m, qk_scale,  #
                    BLOCK_M: tl.constexpr, HEAD_DIM: tl.constexpr, BLOCK_N: tl.constexpr,  #
                    STAGE: tl.constexpr, offs_m: tl.constexpr, offs_n: tl.constexpr,  #
                    N_CTX: tl.constexpr, warp_specialize: tl.constexpr, IS_HOPPER: tl.constexpr):
    # range of values handled by this stage
    if STAGE == 1:
        lo, hi = 0, start_m * BLOCK_M
    elif STAGE == 2:
        lo, hi = start_m * BLOCK_M, (start_m + 1) * BLOCK_M
        lo = tl.multiple_of(lo, BLOCK_M)
    # causal = False
    else:
        lo, hi = 0, N_CTX
    offset_y = off_hz * N_CTX
    offsetk_y = offset_y + lo
    offsetv_y = offset_y + lo
    # loop over k, v and update accumulator
    for start_n in tl.range(lo, hi, BLOCK_N, warp_specialize=warp_specialize):
        start_n = tl.multiple_of(start_n, BLOCK_N)
        # -- compute qk ----
        k = desc_k.load([offsetk_y, 0]).T
... [abridged: truncated at 24 lines of excerpt] ...
```

**Family fields:** As ATT-1 in Triton; online softmax; causal mask; block tiling.

**Annotations:**

- Online softmax recurrence visible (m_i, l_i, acc rescale).
- Block-pointer based K/V streaming.
- Not checked: production variants (sglang flash_attention_v4.py etc.).

### ATT-8. JAX Pallas TPU flash attention

**Provenance:** jax @ `64c594ab` · `jax/experimental/pallas/ops/tpu/flash_attention.py` L342–L420 (`abridged`) · symbol: `_flash_attention_kernel_single_batch` · license Apache-2.0 · language Python (Pallas) · backend TPU · status verified-source, abridged.

TPU flash attention written as a Pallas kernel: Q/K/V tiles with segment ids for variable-length batches, online softmax across KV blocks, MXU dot products. The `q_segment_ids` tiling (excerpt tail) handles ragged batches. The backward (`_flash_attention_dkv_kernel`, L796) and the paged variant (§PAGED-3) are siblings.

```python
def _flash_attention_kernel_single_batch(
    batch_idx: tuple[int, ...],
    q_tile_ref,
    k_tile_ref,
    v_tile_ref,
    ab_tile_ref,
    q_segment_ids_tile_ref,
    kv_segment_ids_tile_ref,  # Input arrays
    o_tile_ref,  # Output arrays
    l_ref,
    m_ref,
    m_scratch_ref,
    l_scratch_ref,
    acc_scratch_ref,
    *,
    causal,
    sm_scale,
    block_k,
    kv_seq_len,
    mask_value,
):
  block_k_major = k_tile_ref.shape[2]
  block_q = q_tile_ref.shape[2]
  head_dim = q_tile_ref.shape[-1]
... [abridged: truncated at 24 lines of excerpt] ...
```

**Family fields:** batch/heads/seq: runtime; head dims: block sizes; Q/K/V: tile refs; causal: segment/mask; softmax: online; MXU accumulation.

**Annotations:**

- Segment ids implement variable-length (ragged) batching without padding.
- Online softmax across KV blocks (same recurrence as ATT-1).
- Not checked: backward kernel, paged variant (excerpted as PAGED-3).

### ATT-9. SageAttention INT8/FP8 QK attention (sm80/sm89/sm90)

**Provenance:** sageattention @ `cd00653e` · `csrc/qattn/qk_int_sv_f16_cuda_sm80.cu` L46–L60 (signature + static asserts; `abridged`) · symbol: `qk_int_sv_f16_attn_kernel` · license Apache-2.0 · language CUDA C++ · backend CUDA · status verified-source, abridged.

SageAttention quantizes Q/K to INT8 (or FP8 on sm89/sm90) while keeping V in FP16, with per-block/per-warp/per-thread quantization granularity (the `static_assert`s enumerate `QuantGranularity::kPerBlock/kPerWarp/kPerThread`). This is the source-present evidence for quantized attention (QK int8/int4, SV f16) — a distinct point in the attention×quantization space.

```cuda
__global__ void qk_int_sv_f16_attn_kernel(int8_t *__restrict__ Q, int8_t *__restrict__ K, half *__restrict__ V, DTypeOut *__restrict__ O, float *__restrict__ Lse,
                      float *__restrict__ Q_scale, float *__restrict__ K_scale, DTypeOut *__restrict__ V_mean,
                      const uint32_t qo_len, const uint32_t kv_len, const uint32_t num_kv_groups,
                      const uint32_t stride_bz_q, const uint32_t stride_seq_q, const uint32_t stride_h_q,
                      const uint32_t stride_bz_k, const uint32_t stride_seq_k, const uint32_t stride_h_k,
                      const uint32_t stride_bz_v, const uint32_t stride_seq_v, const uint32_t stride_h_v,
                      const uint32_t stride_bz_o, const uint32_t stride_seq_o, const uint32_t stride_h_o,
                      float sm_scale)
{
  // compile time check
  static_assert(DTypeQK == DataType::kInt8 || DTypeQK == DataType::kInt4, "DTypeQK must be int8 or int4");
  static_assert(Q_GRAN == QuantGranularity::kPerBlock || Q_GRAN == QuantGranularity::kPerWarp || Q_GRAN == QuantGranularity::kPerThread, "Q_GRAN must be kPerBlock, kPerWarp or kPerThread");
  static_assert(K_GRAN == QuantGranularity::kPerBlock || K_GRAN == QuantGranularity::kPerWarp || K_GRAN == QuantGranularity::kPerThread, "K_GRAN must be kPerBlock, kPerWarp or kPerThread");
  static_assert(std::is_same<DTypeSVAccum, float>::value || !use_inst_buffer, "use_inst_buffer only supports DTypeSVAccum as float");
  static_assert(std::is_same<DTypeSVAccum, float>::value || std::is_same<DTypeSVAccum, half>::value, "DTypeSVAccum must be float or half");
  static_assert(std::is_same<DTypeOut, half>::value || std::is_same<DTypeOut, nv_bfloat16>::value, "DTypeOut must be half or nv_bfloat16");
  static_assert(head_dim % 64 == 0, "head_dim must be a multiple of 64");
  static_assert(!fuse_v_mean || std::is_same<DTypeSVAccum, half>::value, "fuse_v_mean only supports half");
  static_assert(CTA_Q / CTA_K <= 2); // for efficient causal implementation

  using DTypeOut2 = typename std::conditional<std::is_same<DTypeOut, half>::value, half2, nv_bfloat162>::type;

  constexpr uint32_t num_warps_q = CTA_Q / WARP_Q;
  constexpr uint32_t num_warps_k = CTA_K / WARP_K;
... [abridged: truncated at 24 lines of excerpt] ...
```

**Family fields:** Q/K: INT8/INT4/FP8 per-granularity; V: FP16; accumulation: FP32/FP16; quantization granularity: block/warp/thread.

**Annotations:**

- `static_assert(DTypeQK == kInt8 || kInt4)` and granularity asserts document supported formats in source.
- sm89/sm90 FP8 variants exist as separate files (`qk_int_sv_f8_cuda_sm89.cuh`, `_sm90.cu`).
- Not checked: MMA instruction usage (in `mma.cuh`).

### ATT-10. WebGPU / Vulkan / OpenCL / Metal flash attention (llama.cpp multi-backend)

**Provenance:** llama-cpp @ `713fee7f` · `ggml/src/ggml-webgpu/wgsl-shaders/flash_attn.wgsl` L57–L140 + `ggml/src/ggml-vulkan/vulkan-shaders/flash_attn_prefill.comp` L1–L60 + `ggml/src/ggml-opencl/kernels/flash_attn_f16.cl` L43–L100 + `ggml/src/ggml-metal/kernels/fa_f16.metal` L30–L40 (`abridged`) · license MIT · languages WGSL / SPIR-V GLSL / OpenCL C / Metal · backends WebGPU / Vulkan / OpenCL / Metal · status verified-source, abridged.

Four backends, four languages, one algorithm: online-softmax flash attention with template/specialization for head dim and mask. The WebGPU shader (`flash_attn.wgsl`, `calc_softmax_term` + `main`) shows the online recurrence and softcap/mask specializations; the Vulkan prefill shader uses `local_size_x_id` specialization constants; the OpenCL kernel (`flash_attn_f16`) and Metal instantiation table (`fa_f16.metal` host_name template instantiations for dk/dv 32..256) complete the set. kernels.md records all four under flash/prefill attention.

```wgsl
fn calc_softmax_term(kv_idx: u32, q_tile_row: u32, slope: f32) -> f32 {
    var v = select(FLOAT_MIN,
                   f32(inter_shmem[kv_idx + q_tile_row * KV_TILE]) * params.scale,
                   kv_idx < KV_TILE);
#ifdef LOGIT_SOFTCAP
    v = params.logit_softcap * tanh(v);
#endif
#ifdef MASK
    let mask_val = select(0.0, f32(mask_shmem[q_tile_row * KV_TILE + kv_idx]), kv_idx < KV_TILE);
    let mask_term = slope * mask_val;
    v += mask_term;
#endif
    return v;
}

@compute @workgroup_size(WG_SIZE)
fn main(@builtin(workgroup_id) wg_id: vec3<u32>,
    @builtin(local_invocation_id) local_id: vec3<u32>,
    @builtin(subgroup_id) subgroup_id: u32,
    @builtin(subgroup_size) subgroup_size: u32,
    @builtin(num_subgroups) num_subgroups: u32,
    @builtin(subgroup_invocation_id) sg_inv_id: u32) {

    // initialize row max for online softmax
... [abridged: truncated at 24 lines of excerpt] ...
```

**Family fields:** As ATT-1 across four languages; head dims via templates/specialization constants; online softmax in all.

**Annotations:**

- WebGPU: `calc_softmax_term` applies scale + optional softcap + mask per KV index.
- Vulkan: `local_size_x_id = 0` specialization constant selects workgroup size at pipeline creation.
- OpenCL: `flash_attn_f16.cl` kernel; quantized-KV variants (`flash_attn_f32_q4_0.cl`, `_q8_0.cl`) exist as separate files.
- Metal: `fa_f16.metal` is an instantiation table (host_name template instantiations per head dim).


## Attention — decode

Decode attention (single/short query against a KV cache) is source-present as: llama.cpp `fattn-vec.cuh` (ATT-4), vLLM Octave decode (DEC-1), SGLang Triton sparse-MLA decode, WebGPU `flash_attn_vec_split.wgsl` / `flash_attn_vec_blk.wgsl` / `flash_attn_vec_reduce.wgsl`, Vulkan `flash_attn_decode_phase_1/2.comp`, OpenCL `flash_attn_q8_rows.cl`, Metal `fa_vec_*.metal`, and the split-KV combine kernels (`flash_fwd_combine.cu` in flash-attention; `merge_attn_states.cu` in vLLM).

### DEC-1. vLLM Octave decode attention (CDNA MFMA)

**Provenance:** vllm @ `81132543` · `csrc/attention/octave_decode_mfma_cdna.cu` L115–L200 (`abridged`) · symbols: `decode_mfma` (L115), `reduce_mfma` (L520) · license Apache-2.0 · language CUDA/HIP · backend ROCm/HIP (CDNA) · status verified-source, abridged.

Octave decode: `decode_mfma` computes per-head attention with MFMA; `reduce_mfma` (L520) is the split-K reduction when the KV sequence is split across workgroups. The RDNA3 WMMA twin (`octave_decode_wmma_rdna3.cu`) and the `merge_attn_states.cu` LSE-merge kernel (§PAGED) complete the vLLM decode story.

```cuda
__global__ __launch_bounds__(64 * NW) void decode_mfma(
    const QT* __restrict__ Q, const uint8_t* __restrict__ cache,
    const int* __restrict__ block_table, const int* __restrict__ q_to_req,
    const int* __restrict__ q_to_klen, float* __restrict__ mid_o,
    const int* __restrict__ k_signs, float sm_scale, int num_q, int num_q_heads,
    int num_kv_heads, int block_size, int max_blocks, int num_reqs,
    int num_phys_blocks, int num_splits, int min_tps, int num_row_tiles,
    int64_t sq0, int64_t sq1, int64_t scb, int64_t sch, int64_t sct,
    int64_t smo, int64_t smh, int64_t sms) {
  #ifndef OCTAVE_MFMA_STUB
  using F = Format<VB, KC>;
  constexpr int NG = KC ? 1 : 4;  // QK accumulators (one per K scale)
  const int grp = blockIdx.x;
  const int kvh = blockIdx.y;
  const int tid = threadIdx.x;
  const int w = __builtin_amdgcn_readfirstlane(tid >> 6), lane = tid & 63;
  const int col = lane & 15, gq = lane >> 4;
  const int rt = num_row_tiles == 2 ? (w & 1) : 0;
  const int splits_per_block = NW / num_row_tiles;
  const int si =
      blockIdx.z * splits_per_block + (num_row_tiles == 2 ? w >> 1 : w);
  const int hpk = num_q_heads / num_kv_heads;
  const int max_kv = max_blocks * block_size;
  const float sm_log2 = sm_scale * 1.4426950408889634f / LUT_ONE;
... [abridged: truncated at 24 lines of excerpt] ...
```

**Family fields:** batch/heads/seq: runtime; KV cache: paged/block-table; split-K: decode+reduce; online softmax: per-split then LSE merge.

**Annotations:**

- Split-K decode: `decode_mfma` partials + `reduce_mfma` reduction — source-present split-K reduction.
- LSE merge kernel (`merge_attn_states.cu` L18 `merge_attn_states_kernel`) combines split outputs via log-sum-exp.
- Not checked: RDNA3 WMMA decode variant.

### DEC-2. SGLang Triton sparse-MLA decode (DSV4/D SA)

**Provenance:** sglang @ `be59d565` · `python/sglang/kernels/ops/attention/dsa/triton_sparse_mla_decode.py` (wrapper) + `dsa/triton_sparse_mla_prefill.py` L54–L137 (`@triton.jit`) · license Apache-2.0 · language Triton Python · backend Triton (ROCm/CUDA) · status verified-source (prefill excerpted); decode wrapper `not-checked` for kernel body.

SGLang ships Triton sparse-MLA kernels for DeepSeek-style latent attention: `triton_sparse_mla_decode.py` (decode wrapper, references tile-config helpers), `triton_sparse_mla_prefill.py` (three `@triton.jit` kernels at L54/L137/L208). The DSV4 directory (`kernels/ops/attention/dsv4/triton_sparse_decode/`) holds fused decode variants. This is the Triton-backend MLA evidence; the CUDA CUTLASS MLA is §MLA-1.

```python
@triton.jit
def _sparse_mla_prefill_kernel(
    q_ptr,
    kv_ptr,
    idx_ptr,
    len_ptr,
    o_ptr,
    sm_scale,
    topk,
    H: tl.constexpr,
    BLOCK_H: tl.constexpr,
    D_QK: tl.constexpr,
    D_V: tl.constexpr,
    BLOCK_N: tl.constexpr,
    IDX64: tl.constexpr,
):
    t = tl.program_id(0)
    # Token offsets in int64: at h=128 the q offset t*H*D_QK passes 2^31 from
    # t=29128 and the output offset from t=32768, wrapping to another token.
    t64 = t.to(tl.int64)
    D_TAIL: tl.constexpr = D_QK - D_V

    h = tl.arange(0, BLOCK_H)
    hmask = h < H
... [abridged: truncated at 24 lines of excerpt] ...
```

**Family fields:** MLA: compressed KV (latent); sparse selection; Triton `tl.dot`/manual accumulation; split-K buffers (`_get_splitk_bufs`).

**Annotations:**

- Three JIT kernels in the prefill file = multi-stage sparse attention (score → select → attend).
- Decode wrapper references `_gfx950_sparse_mla_decode_tile_config` (ROCm gfx950 tile config).
- Not checked: decode kernel body, DSV4 fused decode.

### DEC-3. llama.cpp WebGPU vec/split/reduce decode attention

**Provenance:** llama-cpp @ `713fee7f` · `ggml/src/ggml-webgpu/wgsl-shaders/flash_attn_vec_split.wgsl`, `flash_attn_vec_blk.wgsl`, `flash_attn_vec_reduce.wgsl` (inventory; not excerpted — `not-checked`) · license MIT · language WGSL · backend WebGPU · status verified-source (files exist); bodies not excerpted.

The WebGPU backend splits decode attention into vec (per-row), blk (blocked), split (K-split), and reduce (combine) shaders — the file naming encodes the split-K decode strategy. Recorded as inventory evidence; bodies `not-checked` to keep this atlas within size budget.

*No code block — see notes.*

**Family fields:** Split-K decode via split+reduce shader pair; online softmax per split.

**Annotations:**

- File inventory is the evidence; kernels.md records `flash_attn_vec_split.wgsl` under WebGPU decode attention.
- Not checked: shader bodies.

### DEC-4. llama.cpp Vulkan decode attention (phase 1/2)

**Provenance:** llama-cpp @ `713fee7f` · `ggml/src/ggml-vulkan/vulkan-shaders/flash_attn_decode_phase_1.comp` L1–L60 (`abridged`) · symbol: `void main()` · license MIT · language SPIR-V GLSL · backend Vulkan · status verified-source, abridged.

Vulkan decode attention is a two-phase shader pair (`flash_attn_decode_phase_1.comp`, `flash_attn_decode_phase_2.comp`): phase 1 computes per-workgroup partials (max/sum/acc over a KV slice), phase 2 reduces them. `local_size_x_id` specialization constants select workgroup size. The prefill counterpart (`flash_attn_prefill.comp`, ATT-10) and sparse variant (`flash_attn_sparse_compact.comp`, §SPARSE) complete the set.

```c
#version 450

#extension GL_EXT_control_flow_attributes : enable
#extension GL_EXT_shader_16bit_storage : require
#extension GL_EXT_shader_explicit_arithmetic_types_float16 : require
#extension GL_KHR_memory_scope_semantics : enable
#extension GL_KHR_shader_subgroup_basic : enable
#extension GL_KHR_shader_subgroup_arithmetic : enable
#extension GL_KHR_cooperative_matrix : enable
#extension GL_EXT_shared_memory_block : enable

layout (local_size_x_id = 0, local_size_y = 1, local_size_z = 1) in;

layout (binding = 0) readonly buffer Q {float16_t data_q[];};
layout (binding = 1) readonly buffer KV4 {f16vec4 data_kv4[];};
layout (binding = 2) readonly buffer M {float16_t data_m[];};
layout (binding = 3) buffer P {float16_t data_p[];};
layout (binding = 4) buffer MAX {float data_max[];};
layout (binding = 5) readonly buffer BT {float data_bias_table[];};
layout (binding = 6) readonly buffer BI {int data_bias_idx[];};

layout (push_constant) uniform parameter
{
    uint neq1;
... [abridged: truncated at 24 lines of excerpt] ...
```

**Family fields:** Split-K decode (phase 1/2); online softmax per phase; specialization-constant workgroup.

**Annotations:**

- Two-phase = split-K decode with a reduction phase.
- Specialization constants (`local_size_x_id = 0`) for workgroup size.
- Not checked: phase 2 body.

### DEC-5. llama.cpp OpenCL quantized-KV decode attention (`flash_attn_q8_rows.cl`)

**Provenance:** llama-cpp @ `713fee7f` · `ggml/src/ggml-opencl/kernels/flash_attn_q8_rows.cl` L5–L55 (`abridged`) · symbol: `kernel_fa_q8_rows_f16` · license MIT · language OpenCL C · backend OpenCL · status verified-source, abridged.

OpenCL decode attention with Q8_0-quantized KV cache (`flash_attn_q8_rows.cl`; the family includes `flash_attn_f32_q4_0.cl`, `flash_attn_f32_q8_0.cl`, `flash_attn_q8_rows.cl`). Quantized KV cache + decode attention is the source-present evidence for the "quantized KV" attention variant.

```c
kernel void kernel_fa_q8_rows_f16(
        global const char * src, ulong off_src, ulong nb1, ulong nb2,
        global char * dq, global half * dd,
        int ne0, int nrow, int nhead
) {
    const int nblk = ne0 / 32;
    const int gid  = get_global_id(0);
    if (gid >= nblk*nrow*nhead) {
        return;
    }
    const int b = gid % nblk;
    const int r = (gid / nblk) % nrow;
    const int h = gid / (nblk*nrow);

    global const half * p = (global const half *)(src + off_src + (ulong)h*nb2 + (ulong)r*nb1) + b*32;
    float v[32];
    float amax = 0.0f;
    #pragma unroll
    for (int i = 0; i < 8; ++i) {
        const float4 x = convert_float4(vload4(i, p));
        v[i*4+0] = x.s0;
        v[i*4+1] = x.s1;
        v[i*4+2] = x.s2;
        v[i*4+3] = x.s3;
... [abridged: truncated at 24 lines of excerpt] ...
```

**Family fields:** KV cache: Q8_0 quantized; decode; online softmax; dequant fused into attention.

**Annotations:**

- Q8_0 KV cache dequantized inside the attention kernel.
- Not checked: f32_q4_0 variant.

### DEC-6. llama.cpp Metal decode attention (`fa_vec_f16.metal`)

**Provenance:** llama-cpp @ `713fee7f` · `ggml/src/ggml-metal/kernels/fa_vec_f16.metal` L1–L50 (header; `abridged`) · license MIT · language Metal · backend Metal (Apple) · status verified-source; body not excerpted (file is an instantiation/header wrapper like `fa_f16.metal`).

The Metal backend has a full `fa_vec_*` family (`fa_vec_f16/f32/q4_0/q4_1/q5_0/q5_1/q8_0.metal`) mirroring the CUDA/SYCL vec decode path, including quantized-KV decode variants. Recorded as inventory evidence; the `fa_common.metal`/`fa_vec_common.metal` headers hold the shared templates.

*No code block — see notes.*

**Family fields:** As DEC-5 for Metal; quantized-KV decode variants per weight type.

**Annotations:**

- File inventory (`fa_vec_*.metal`, 8 files) is the evidence for Metal decode + quantized KV.
- Not checked: template bodies.


## Attention — paged / KV-cache

Paged attention (block tables, KV append/insert, cache layout) is source-present as: vLLM `cache_kernels.cu` (`reshape_and_cache_kernel` + MLA concat variants + FP8 convert/gather), vLLM `cache_kernels_fused.cu` (fused MLA+RoPE+cache), JAX/Pallas `paged_attention_kernel.py` + `ragged_paged_attention/`, llama.cpp `get_rows`/`set_rows` (KV gather/scatter, §EMB), SGLang Triton KV ops (`not-checked`), and the block-table machinery in each runtime.

### PAGED-1. vLLM `reshape_and_cache_kernel` (paged KV append)

**Provenance:** vllm @ `81132543` · `csrc/cache_kernels.cu` L266–L335 (`abridged`) · symbol: `reshape_and_cache_kernel` · license Apache-2.0 · language CUDA C++ · backend CUDA · status verified-source, abridged.

The canonical paged-KV append: for each token, compute the (block, offset) from `slot_mapping`, then scatter K/V into the paged cache layout `[num_blocks, num_heads, head_size/x, block_size, x]` (K) and `[num_blocks, num_heads, head_size, block_size]` (V). The comment block in the signature documents the cache shapes in source. Sibling kernels in the same file: `reshape_and_cache_flash_kernel` (L336), `reshape_and_cache_flash_kernel_asym` (L428), `concat_and_cache_mla_kernel` (L492, §MLA), `convert_fp8_kernel` (L1263, §QUANT), `gather_and_maybe_dequant_cache_page` (L1392), `cp_gather_*` (L1600+).

```cuda
__global__ void reshape_and_cache_kernel(
    const scalar_t* __restrict__ key,    // [num_tokens, num_heads, head_size]
    const scalar_t* __restrict__ value,  // [num_tokens, num_heads, head_size]
    cache_t* __restrict__ key_cache,     // [num_blocks, num_heads, head_size/x,
                                         // block_size, x]
    cache_t* __restrict__ value_cache,   // [num_blocks, num_heads, head_size,
                                         // block_size]
    const int64_t* __restrict__ slot_mapping,  // [num_tokens]
    const int key_stride, const int value_stride, const int num_heads,
    const int head_size, const int block_size, const int x,
    const float* k_scale, const float* v_scale, const bool interleaved_v) {
  const int64_t token_idx = blockIdx.x;
  const int64_t slot_idx = slot_mapping[token_idx];
  if (slot_idx < 0) {
    return;
  }

  const int64_t block_idx = slot_idx / block_size;
  const int64_t block_offset = slot_idx % block_size;
  const int h_block_count = head_size / x;  // head_size//x

  const int h_block_idx = threadIdx.x;
  if (h_block_idx >= num_heads * h_block_count) {
    return;
... [abridged: truncated at 24 lines of excerpt] ...
```

**Family fields:** KV cache: paged (block_size × x packing); append: scatter via slot_mapping; layout: [blocks, heads, head_size/x, block_size, x]; dispatch: slot_mapping.

**Annotations:**

- `slot_mapping` maps token → cache slot; block table indirection is host-side.
- Cache layout documented in the signature comment (source-present).
- Asym K/V variant (L428) supports differing K/V cache dtypes.
- Not checked: block-table construction (runtime).

### PAGED-2. vLLM fused MLA+RoPE+cache (`cache_kernels_fused.cu`)

**Provenance:** vllm @ `81132543` · `csrc/cache_kernels_fused.cu` L24–L110 (`abridged`) · symbol: `concat_and_cache_mla_rope_fused_kernel` · license Apache-2.0 · language CUDA C++ · backend CUDA · status verified-source, abridged.

A source-fused kernel: MLA key concatenation + RoPE + cache insertion in one launch (see §FUSE for the fusion analysis). The filename itself is not the evidence — the kernel body is: it applies rotary embedding to the MLA key part and writes the concat result into the cache. The non-fused chain (separate RoPE kernel + separate cache kernel) is the equivalent unfused baseline.

```cuda
__global__ void concat_and_cache_mla_rope_fused_kernel(
    const int64_t* __restrict__ positions,  // [num_tokens]
    qk_t* __restrict__ q_pe,        // [num_tokens, num_q_heads, rot_dim]
    qk_t* __restrict__ k_pe,        // [num_tokens, rot_dim]
    const qk_t* __restrict__ kv_c,  // [num_tokens, kv_lora_rank]
    const cos_sin_t* __restrict__ rope_cos_sin_cache,  // [max_position, 2,
                                                       // rot_dim // 2]
    const int rot_dim, const int64_t q_pe_stride_token,
    const int64_t q_pe_stride_head, const int64_t k_pe_stride,
    const int64_t kv_c_stride, const int num_q_heads,
    cache_t* __restrict__ kv_cache,  // [num_blocks, block_size, (kv_lora_rank +
                                     // rot_dim)]
    const int64_t* __restrict__ slot_mapping,  // [num_tokens]
    const int block_stride, const int entry_stride, const int kv_lora_rank,
    const int block_size, const float* kv_cache_quant_scale) {
  // Each thread block is responsible for one token.
  const int64_t token_idx = blockIdx.x;
  const int64_t slot_idx = slot_mapping[token_idx];
  // NOTE: slot_idx can be -1 if the token is padded
  if (slot_idx < 0) {
    return;
  }
  const int64_t pos = positions[token_idx];

... [abridged: truncated at 24 lines of excerpt] ...
```

**Family fields:** MLA cache + RoPE + append fused; see §FUSE-3 for traffic/launch analysis.

**Annotations:**

- Fusion verified by kernel body (RoPE math + cache write in one kernel), not by name.
- Unfused equivalent: `rotary_embedding_kernel` (pos_encoding_kernels.cu) + `concat_and_cache_mla_kernel` (cache_kernels.cu L492).
- Not checked: launch configuration (host-side).

### PAGED-3. JAX Pallas TPU paged flash attention

**Provenance:** jax @ `64c594ab` · `jax/experimental/pallas/ops/tpu/paged_attention/paged_attention_kernel.py` L119–L200 (`abridged`) · symbol: `paged_flash_attention_kernel` · license Apache-2.0 · language Python (Pallas) · backend TPU · status verified-source, abridged.

TPU paged attention: block-table indirection (`compute_block_indices`, `advance_b`, `advance_to_next_non_zero_length` in the excerpt) walks page tables per batch element, with optional dequantization (`_maybe_dequantize`, L90) for quantized KV caches. The `ragged_paged_attention/` sibling adds ragged batching. This is the TPU paged-attention evidence.

```python
def paged_flash_attention_kernel(
    lengths_ref,
    page_indices_ref,
    buffer_index_ref,
    init_flag_ref,
    q_ref,
    k_pages_hbm_ref,
    k_scales_pages_hbm_ref,
    v_pages_hbm_ref,
    v_scales_pages_hbm_ref,
    o_ref,
    m_ref,
    l_ref,
    k_vmem_buffer,
    k_scales_vmem_buffer,
    v_vmem_buffer,
    v_scales_vmem_buffer,
    k_sems,
    v_sems,
    *,
    batch_size: int,
    pages_per_compute_block: int,
    pages_per_sequence: int,
    mask_value: float,
... [abridged: truncated at 24 lines of excerpt] ...
```

**Family fields:** KV cache: paged (block table); dequant: optional; ragged: sibling kernel; TPU MXU accumulation.

**Annotations:**

- Block-table walk functions (`compute_block_indices`, `advance_*`) are the paged indirection.
- Dequantization hook for quantized KV (`_maybe_dequantize`).
- Not checked: ragged variant, quantization utils.

### PAGED-4. llama.cpp KV gather/scatter (`get_rows.cu` / `set-rows.cu`) — see §EMB

**Provenance:** llama-cpp @ `713fee7f` · `ggml/src/ggml-cuda/getrows.cu` L6–L43 + `set-rows.cu` L8–L70 (excerpted as §EMB-1/EMB-2) · status verified-source.

Cross-reference: the KV-cache gather/scatter primitives (`get_rows`/`set_rows`) are excerpted under the embedding family (§EMB-1, §EMB-2); the Vulkan `get_rows_back.comp` (§LT-12) is the backward/scatter variant. Paged-attention block tables in llama.cpp are runtime-side (ggml backend), not a separate kernel.

*No code block — see notes.*

**Family fields:** See §EMB.

**Annotations:**

- See §EMB-1, §EMB-2, §LT-12.


## Attention — MLA (multi-head latent attention)

MLA (compressed latent KV, query/key transforms, absorbed vs non-absorbed forms) is source-present as: vLLM CUTLASS SM100 MLA (`sm100_cutlass_mla_kernel.cu`), vLLM MLA cache concat kernels (`cache_kernels.cu` L492+), vLLM fused DSV4 QK-norm+RoPE+KV-insert (`fused_deepseek_v4_qnorm_rope_kv_insert_kernel.cu`), SGLang Triton sparse-MLA (§DEC-2) + `flash_mla_sm120_triton.py`, flash-attention FA4 MLA CuTe-DSL variants (§ATT-3), and the DeepGEMM/DeepEP ecosystem wrappers. The absorbed vs non-absorbed distinction is a runtime/model-level choice; the kernels below are the source-present MLA compute.

### MLA-1. vLLM CUTLASS SM100 MLA decode kernel

**Provenance:** vllm @ `81132543` · `csrc/attention/mla/sm100_cutlass_mla_kernel.cu` L1–L80 (host launch; `abridged`) · symbols: `sm100_cutlass_mla_decode` (L36, L225), `runMla` (L191) · license Apache-2.0 · language CUDA C++ (CUTLASS) · backend CUDA (sm100) · status verified-source; device kernel in `cutlass_sm100_mla/` (not excerpted — `not-checked`).

The host-side launcher for CUTLASS-based MLA decode on Blackwell: it validates input dtypes (`STD_TORCH_CHECK(false, "Unsupported input data type of MLA")` at L256) and dispatches to the CUTLASS MLA collective. The actual decode kernel lives in `csrc/attention/mla/cutlass_sm100_mla/` (CUTLASS collective mainloop; `not-checked`). The MLA latent-space GEMM (compressed KV) is the kernel-family evidence; the absorbed/non-absorbed form choice is model-side.

```cuda
/*
Copyright (c) 2025, NVIDIA CORPORATION.  All rights reserved.
Copyright 2025 SGLang Team. All Rights Reserved.

Licensed under the Apache License, Version 2.0 (the "License");
you may not use this file except in compliance with the License.
You may obtain a copy of the License at

    http://www.apache.org/licenses/LICENSE-2.0

Unless required by applicable law or agreed to in writing, software
distributed under the License is distributed on an "AS IS" BASIS,
WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
See the License for the specific language governing permissions and
limitations under the License.
==============================================================================*/
/*
 * Taken from SGLANG PR https://github.com/sgl-project/sglang/pull/6929
 * by Alcanderian JieXin Liang
 */
#include "torch_utils.h"

#include <torch/csrc/stable/library.h>

... [abridged: truncated at 24 lines of excerpt] ...
```

**Family fields:** MLA: latent compressed KV; decode; CUTLASS sm100 collective; dtype-gated.

**Annotations:**

- Dtype validation + dispatch is the source-present evidence; device collective not excerpted.
- Sibling: `cutlass_sm100_mla/` directory (CUTLASS MLA collective).
- Not checked: device kernel, absorbed-form GEMM.

### MLA-2. vLLM fused DSV4 QK-norm + RoPE + KV-insert

**Provenance:** vllm @ `81132543` · `csrc/fused_deepseek_v4_qnorm_rope_kv_insert_kernel.cu` L480–L560 (`abridged`) · symbols: `fusedDeepseekV4QNormRopeKVRopeQuantInsertKernel` (L480), `...ReducedGrid` (L571), `fusedDeepseekV4FullCacheKernel` (L805) · license Apache-2.0 · language CUDA C++ · backend CUDA · status verified-source, abridged.

A heavily source-fused kernel: QK-norm + RoPE + KV quantization + cache insertion in one launch (the filename lists the fusion; the kernel body confirms it). Three variants (standard, reduced-grid, full-cache) show shape-adaptive fusion. The sibling `fused_minimax_m3_qknorm_rope_kv_insert_kernel.cu` and `fused_muse_spark_qknorm_rope_kv_insert_*.cu` apply the same pattern to other model families — fusion is a recurring source pattern here, not a name.

```cuda
__global__ void fusedDeepseekV4QNormRopeKVRopeQuantInsertKernel(
    scalar_t_in const* __restrict__ q_in,      // [N, num_heads_q,      512]
    scalar_t_in* __restrict__ q_out,           // [N, kNumHeadsQPadded, 512]
    scalar_t_in const* __restrict__ kv_in,     // [N, 512] bf16
    uint8_t* __restrict__ k_cache,             // [num_blocks, block_stride]
    int64_t const* __restrict__ slot_mapping,  // [num_tokens_insert] i64
    int64_t const* __restrict__ position_ids,  // [N] i64
    float const* __restrict__ cos_sin_cache,   // [max_pos, 64] fp32
    float const eps,
    int const num_tokens_full,    // = q.size(0) = kv.size(0)
    int const num_tokens_insert,  // = slot_mapping.size(0), ≤ num_tokens_full
    int const num_heads_q,        // live Q heads (input layout)
    int const cache_block_size,   // tokens per paged-cache block
    int const kv_block_stride,    // bytes per paged-cache block
    bool const kv_mxfp8,          // V4.1 all-dims MXFP8 record
    bool const apply_q_rope) {    // rotate Q too, not just KV
#if (!defined(__CUDA_ARCH__) || __CUDA_ARCH__ < 800) && !defined(USE_ROCM)
  // BF16 _typeConvert specialization is unavailable on pre-Ampere.  The
  // DeepseekV4 kernel only runs with bf16 inputs in practice, so compile a
  // no-op stub for sm_70/sm_75 to keep multi-arch builds happy.
  if constexpr (std::is_same_v<scalar_t_in, c10::BFloat16>) {
    return;
  } else {
#endif
... [abridged: truncated at 24 lines of excerpt] ...
```

**Family fields:** QK-norm + RoPE + KV quant + insert fused; see §FUSE-3.

**Annotations:**

- Three kernel variants in one file = fusion with shape-adaptive grids.
- Fusion verified by body (norm + rope + quant + insert), not name.
- Unfused equivalent: separate QK-norm + RoPE (pos_encoding_kernels.cu) + cache insert (cache_kernels.cu).
- Not checked: launch config.

### MLA-3. SGLang Triton flash-MLA (sm120) + sparse-MLA decode

**Provenance:** sglang @ `be59d565` · `python/sglang/kernels/ops/attention/flash_mla_sm120_triton.py`, `dsa/triton_sparse_mla_decode.py` (inventory; prefill excerpted as §DEC-2) · license Apache-2.0 · language Triton Python · backend Triton · status verified-source (files exist); bodies `not-checked` beyond §DEC-2.

SGLang's Triton MLA path: `flash_mla_sm120_triton.py` (sm120/Blackwell consumer), the DSA sparse-MLA family (§DEC-2), and `cutedsl_mla_backend.py`/`cutedsl_gdn.py` (CuTe-DSL backends). The `aiter_triton_mla.py` (srt/layers) is a backend resolver, not a kernel. Recorded as inventory; §DEC-2 carries the excerpt.

*No code block — see notes.*

**Family fields:** MLA: Triton + CuTe-DSL variants; sparse selection; see §DEC-2.

**Annotations:**

- Inventory is the evidence; §DEC-2 excerpt covers the Triton sparse-MLA kernels.
- Not checked: sm120 Triton MLA body, CuTe-DSL MLA backend.

### MLA-4. FlashAttention-4 MLA CuTe-DSL variants (sm100)

**Provenance:** flash-attention @ `373c36b3` · `flash_attn/cute/flash_fwd_mla_sm100.py`, `flash_fwd_mla_1cta_sm100.py`, `flash_fwd_mla_1cta_kb64_sm100.py`, `flash_bwd_mla_dk_sm100.py`, `flash_bwd_mla_dq_dqv_sm100.py` (inventory; not excerpted — `not-checked`) · license BSD-3-Clause · language Python (CuTe DSL) · backend CUDA (sm100) · status verified-source (files exist); bodies not excerpted.

FA4 ships MLA forward and backward as CuTe-DSL kernels for Blackwell, including 1-CTA and KB64 variants (the `1cta` naming refers to CTA group size in the tcgen05 multicast). The `benchmark_mla_decode.py` at the package root is the benchmark harness. Recorded as inventory evidence for MLA on the CuTe-DSL path; mechanism matches §ATT-3/§GEMM-1.

*No code block — see notes.*

**Family fields:** MLA forward+backward, sm100, CuTe-DSL; CTA-group variants.

**Annotations:**

- File inventory (`flash_fwd_mla_*`, `flash_bwd_mla_*`) is the evidence.
- Not checked: DSL bodies.


## Attention — sliding window / local / sparse

Sliding-window, local, and sparse attention are source-present as: llama.cpp `fattn.cu` `flash_attn_mask_to_sparse_indices` (mask→sparse index conversion), `lightning-indexer.cu` (linear-attention-style indexer), SGLang `minimax_sparse_ops` + `qsa/` + `deep_select.py`, vLLM `csrc/attention/dsa/fused_mqa_topk` + `topk/`, Vulkan `flash_attn_sparse_compact.comp`, SGLang SYCL `fattn-sparse.cpp`, and the WebGPU `flash_attn.wgsl` MASK specialization (§ATT-10). Attention sinks appear in the mask/sparse machinery rather than as a named kernel.

### SPARSE-1. llama.cpp CUDA sparse-attention index conversion (`flash_attn_mask_to_sparse_indices`)

**Provenance:** llama-cpp @ `713fee7f` · `ggml/src/ggml-cuda/fattn.cu` L13–L60 (`abridged`) · symbol: `flash_attn_mask_to_sparse_indices` · license MIT · language CUDA C++ · backend CUDA · status verified-source, abridged.

Converts a dense attention mask (sliding window / local / arbitrary) into a sparse index list that the flash-attention kernel consumes — the "masking + KV-pruning + indexing" mechanism the README asks about. The SYCL twin is `fattn-sparse.cpp` (§SPARSE-2); the Vulkan sparse variant is `flash_attn_sparse_compact.comp` (§SPARSE-3).

```cuda
static __global__ void flash_attn_mask_to_sparse_indices(
        const half * mask_ptr, int32_t * indices_ptr, int32_t * counts_ptr, const int ne30, const int n_queries,
        const int n_kv_max, const int64_t s31, const int64_t s33) {
    ggml_cuda_pdl_sync();

    constexpr int warp_size = ggml_cuda_get_physical_warp_size();
    constexpr int values_per_lane = 8;
    const int tid      = threadIdx.x;
    const int warp     = tid / warp_size;
    const int lane     = tid % warp_size;
    const int sequence = blockIdx.y;
    const int group    = blockIdx.x;

    const int q0 = group*ncols1;
    const int q1 = min(q0 + ncols1, n_queries);

    const half * mask = mask_ptr + sequence*s33 + q0*s31;
    int32_t * indices = indices_ptr + (int64_t(sequence)*gridDim.x + group)*n_kv_max;

    __shared__ int warp_offsets[256/warp_size];
    __shared__ int row_count;
    __shared__ int chunk_count;

    if (tid == 0) {
... [abridged: truncated at 24 lines of excerpt] ...
```

**Family fields:** Sparse: index list from mask; sliding-window/local via mask; KV-pruning: index selection.

**Annotations:**

- Mask→index conversion is the sparse-attention entry point; the attention kernel then gathers only selected KV.
- Not checked: downstream gather kernel.

### SPARSE-2. llama.cpp SYCL sparse flash attention (`fattn-sparse.cpp`)

**Provenance:** llama-cpp @ `713fee7f` · `ggml/src/ggml-sycl/fattn-sparse.cpp` L29–L95 (`abridged`) · symbols: `sparse_fa_compact_mask`, `sparse_fa_gather_rows`, `sparse_fa_gather_mask` · license MIT · language SYCL · backend SYCL · status verified-source, abridged.

The SYCL sparse path compacts masks and gathers rows/masks for sparse attention (three helper kernels in the excerpt). The L205 comment notes a Level Zero ordering subtlety ("a queue memset is not always ordered before the next kernel") — a source-present synchronization note.

```cpp
static void sparse_fa_compact_mask(sycl::queue * stream,
                                   const sycl::half * __restrict__ mask,
                                   int32_t * __restrict__ indices,
                                   int32_t * __restrict__ count,
                                   const int64_t n_kv,
                                   const int64_t n_kv_g) {
    constexpr size_t WG = 256;
    const size_t global = (size_t) GGML_PAD(n_kv, (int64_t) WG);

    stream->parallel_for(
        sycl::nd_range<1>(sycl::range<1>(global), sycl::range<1>(WG)),
        [=](sycl::nd_item<1> item) {
            const int64_t i = (int64_t) item.get_global_id(0);
            if (i >= n_kv || !sycl::isfinite((float) mask[i])) {
                return;
            }

            sycl::atomic_ref<int32_t,
                             sycl::memory_order::relaxed,
                             sycl::memory_scope::device,
                             sycl::access::address_space::global_space> ctr(*count);

            const int32_t pos = ctr.fetch_add(1);
            if (pos < (int32_t) n_kv_g) {
... [abridged: truncated at 24 lines of excerpt] ...
```

**Family fields:** Sparse: mask compaction + row gather; SYCL queue ordering note.

**Annotations:**

- Three helpers: compact mask, gather rows, gather mask.
- L205 comment = source-present sync note (Level Zero memset ordering).
- Not checked: attention kernel consuming the sparse indices.

### SPARSE-3. llama.cpp Vulkan sparse flash attention (`flash_attn_sparse_compact.comp`)

**Provenance:** llama-cpp @ `713fee7f` · `ggml/src/ggml-vulkan/vulkan-shaders/flash_attn_sparse_compact.comp` L45–L90 (`abridged`) · symbol: `void main()` · license MIT · language SPIR-V GLSL · backend Vulkan · status verified-source, abridged.

The Vulkan sparse-attention compact shader: compacts sparse indices/masks before the attention phases (§DEC-4). Part of the Vulkan flash-attention family (`flash_attn.comp`, `flash_attn_cm1/cm2.comp`, `flash_attn_prefill.comp`, `flash_attn_decode_phase_1/2.comp`, `flash_attn_mask_opt.comp`).

```c
void main() {
    const uint i1 = gl_WorkGroupID.x;
    const uint i2 = gl_WorkGroupID.y;
    const uint i3 = gl_WorkGroupID.z;
    const uint tid = gl_LocalInvocationIndex;

    const uint m_base   = i3 * p.nbm3 + i2 * p.nbm2 + i1 * p.nbm1;
    const uint out_base = ((i3 * p.nem2 + i2) * p.nem1 + i1) * p.n_kv_max;

#ifdef USE_SUBGROUPS
    const uint sg   = gl_SubgroupID;
    const uint lane = gl_SubgroupInvocationID;
    const uint seg  = (p.KV + gl_NumSubgroups - 1) / gl_NumSubgroups;
    const uint seg_begin = min(sg * seg, p.KV);
    const uint seg_end   = min(seg_begin + seg, p.KV);

    // Lanes read consecutive positions, so each step is one coalesced load.
    uint count = 0;
    for (uint k0 = seg_begin; k0 < seg_end; k0 += gl_SubgroupSize) {
        const uint k = k0 + lane;
        count += subgroupBallotBitCount(subgroupBallot(k < seg_end && is_selected(m_base + k)));
    }
    if (subgroupElect()) {
        counts_sh[sg] = count;
... [abridged: truncated at 24 lines of excerpt] ...
```

**Family fields:** Sparse: index compaction; Vulkan specialization constants.

**Annotations:**

- Compaction precedes the phase-1/2 decode or prefill attention.
- Not checked: mask_opt variant.

### SPARSE-4. llama.cpp CUDA lightning indexer (`lightning_indexer_kernel_*`)

**Provenance:** llama-cpp @ `713fee7f` · `ggml/src/ggml-cuda/lightning-indexer.cu` L20–L100 (`abridged`) · symbols: `lightning_indexer_kernel_mma` (L20), `_vec` (L190), `_tile` (L336) · license MIT · language CUDA C++ · backend CUDA · status verified-source, abridged.

The `lightning-indexer` family (README long-tail list) is a sparse-attention indexer: three kernel variants (MMA, vec, tile) select which KV blocks/tokens to attend to. The Vulkan twin (`lightning_indexer.comp`) and the SGLang `minimax_sparse_ops`/`deep_select.py` are siblings. This is source-present sparse-selection compute, not a name-based inference.

```cuda
static __global__ void lightning_indexer_kernel_mma(
        const float * Q, const char * K, const float * W, const half * M, float * dst,
        int64_t n_stream, int64_t n_batch, int64_t n_kv,
        size_t nb1, size_t nb2, size_t nb3,
        size_t nbq1, size_t nbq2, size_t nbq3,
        size_t nbk1, size_t nbk2, size_t nbk3,
        size_t nbw1, size_t nbw2, size_t nbw3,
        size_t nbm1, size_t nbm2, size_t nbm3,
        int64_t nem3
    ) {
    constexpr int MMA_DIM = 16;
    constexpr int WAVE_SIZE = ggml_cuda_get_physical_warp_size();
    constexpr int THREADS_PER_BLOCK = WARPS_PER_BLOCK * WAVE_SIZE;
    constexpr int N_EMBD_PADDED = N_EMBD + 8;
    constexpr int K_VECS_PADDED = K_VECS_PER_BLOCK + 8;
    constexpr int HEAD_CHUNK    = MMA_DIM;
    constexpr int N_HEAD_CHUNKS = N_HEAD / HEAD_CHUNK;
    constexpr int N_KV_TILES    = K_VECS_PER_BLOCK / MMA_DIM;
    constexpr int N_EMBD_TILES  = N_EMBD / MMA_DIM;

    static_assert(N_HEAD           % MMA_DIM == 0, "N_HEAD must be a multiple of 16");
    static_assert(N_EMBD           % MMA_DIM == 0, "N_EMBD must be a multiple of 16");
    static_assert(K_VECS_PER_BLOCK % MMA_DIM == 0, "K_VECS_PER_BLOCK must be a multiple of 16");

... [abridged: truncated at 24 lines of excerpt] ...
```

**Family fields:** Sparse selection: indexer kernels; MMA/vec/tile variants.

**Annotations:**

- Three variants (MMA/vec/tile) = shape-adaptive sparse selection.
- Not checked: selection criterion (in-file).

### SPARSE-5. SGLang sparse-attention backends (inventory)

**Provenance:** sglang @ `be59d565` · `python/sglang/kernels/ops/attention/minimax_sparse_ops/`, `qsa/`, `deep_select.py`, `srt/layers/attention/minimax_sparse/`, `qwen_sparse_attn_backend.py` (inventory; not excerpted — `not-checked`) · license Apache-2.0 · language Python/Triton · backend Triton/CUDA/ROCm · status verified-source (files exist); bodies not excerpted.

SGLang carries several sparse-attention backend families (MiniMax sparse, QSA, DeepSeek V4 sparse decode, Qwen sparse). Recorded as inventory evidence for the sparse/local family on the Triton+ROCm path; §DEC-2 carries the Triton sparse-MLA excerpt.

*No code block — see notes.*

**Family fields:** Sparse/local: multiple backend families; see §DEC-2 for excerpt.

**Annotations:**

- Inventory is the evidence; kernels.md records sglang sparse backends.
- Not checked: bodies.


## RoPE / positional

Canonical row: [`kernels.md` § RoPE / positional](kernels.md). Per README step 13, RoPE fields recorded per snippet: Q/K + rotary pairs + head dims + positions + inverse frequencies + scaling + interleaved + half-split + complex + partial-rotary + in-place + cache + dispatch. RoPE is source-present across CUDA, SYCL, Vulkan, OpenCL, Metal, WebGPU, Triton (sglang/xformers), and the vLLM pos-encoding kernel; the llama.cpp `rope.cu`/`rope.cpp` family carries the neox/normal/multi/vision variants, and the `add-id`/`rope_multi` kernels carry m-rope (multi-modal rope with per-section frequencies).

### ROPE-1. llama.cpp CUDA RoPE (`rope_norm` / `rope_neox` / `rope_multi` / `rope_vision`)

**Provenance:** llama-cpp @ `713fee7f` · `ggml/src/ggml-cuda/rope.cu` L44–L125 (`rope_norm`, abridged) + L126–L180 (`rope_neox`) + L233–L280 (`rope_multi`) · license MIT · language CUDA C++ · backend CUDA (hipified for ROCm) · status verified-source, abridged.

Four RoPE variants in one file: `rope_norm` (norm-style, interleaved pairs), `rope_neox` (NeoX/half-split rotation), `rope_multi` (m-rope: per-section frequency tables for multi-modal inputs), `rope_vision` (vision tower). The half-split vs interleaved distinction is source-present: `rope_neox` rotates `(x[i], x[i + n_dims/2])` pairs (half-split), while `rope_norm`/`rope_multi` use adjacent pairs (interleaved). Inverse frequencies come from `freq_factors`/`theta_scale`/YaRN `corr_dims` (the `rope_yarn` helper in the SYCL twin shows the ramp). positions come from `pos`/`row_indices`.

```cuda
static __global__ void rope_norm(const T *            x,
                                 D *                  dst,
                                 const int            ne00,
                                 const int            ne01,
                                 const int            ne02,
                                 const int            s01,
                                 const int            s02,
                                 const int            s03,
                                 const int            s1,
                                 const int            s2,
                                 const int            s3,
                                 const int            n_dims,
                                 const int            n_offs,
                                 const int32_t *      pos,
                                 const float          freq_scale,
                                 const float          ext_factor,
                                 const float          attn_factor,
                                 const rope_corr_dims corr_dims,
                                 const float          theta_scale,
                                 const float *        freq_factors,
                                 const int64_t *      row_indices,
                                 const int            set_rows_stride,
                                 const bool           inplace) {
    const int i0 = 2*(blockDim.y*blockIdx.y + threadIdx.y);
... [abridged: truncated at 24 lines of excerpt] ...
```

**Family fields:** Q/K: same transform applied to both (graph-level); rotary pairs: n_dims (interleaved) or n_dims/2-separated (half-split); head dims: runtime; positions: `pos`/`row_indices`; inverse frequencies: `freq_factors`/`theta_scale`; scaling: freq_scale/ext_factor/attn_factor/YaRN; interleaved+half-split: both source-present; partial-rotary: n_dims < head_dim; in-place: aliasing allowed; dispatch: 4 variants by op.

**Annotations:**

- `rope_norm` (L44): interleaved pairs, `n_dims` rotary dimensions, `freq_scale`/`ext_factor`/`attn_factor` scaling, YaRN `corr_dims`. partial-rotary: `n_dims < head_dim` leaves the tail unrotated.
- `rope_neox` (L126): half-split rotation (pairs separated by `n_dims/2`).
- `rope_multi` (L233): m-rope with per-section frequency tables (`freq_factors`, `mrope_sections` in the SYCL twin).
- In-place vs out-of-place: `dst` may alias `x` (the kernel reads then writes per element); the graph backend decides.
- Not checked: `rope_vision` body, dispatch (`rope.cuh`).

### ROPE-2. llama.cpp SYCL RoPE (`rope.cpp` — YaRN + m-rope sections)

**Provenance:** llama-cpp @ `713fee7f` · `ggml/src/ggml-sycl/rope.cpp` L41–L110 (`abridged`) · symbol: `rope_norm` template + `rope_yarn` helper · license MIT · language SYCL · backend SYCL · status verified-source, abridged.

The SYCL RoPE mirrors the CUDA one and additionally shows the YaRN extrapolation helper (`rope_yarn`: `theta_interp = freq_scale * theta_extrap`, ramp mixing, `mscale` attenuation) and the `mrope_sections` struct for multi-modal rope. The `sycl::cos/sin` and `sycl::log` calls map to the device math library. This is the source-present evidence that RoPE scaling (freq_scale, YaRN, mscale) is implemented identically across backends.

```cpp
static void rope_norm(const T *x, D *dst, const int ne00, const int ne01,
                      const int ne02, const int s01, const int s02,
                      const int s03, const int s1, const int s2, const int s3,
                      const int n_dims, const int n_offs, const int32_t *pos,
                      const float freq_scale, const float ext_factor,
                      const float attn_factor, const rope_corr_dims corr_dims,
                      const float theta_scale, const float *freq_factors,
                      const int64_t *row_indices, const int set_rows_stride) {
    auto item_ct1 = sycl::ext::oneapi::this_work_item::get_nd_item<3>();
    const int i0 = 2 * (item_ct1.get_local_range(1) * item_ct1.get_group(1) +
                        item_ct1.get_local_id(1));

    if (i0 >= ne00) {
        return;
    }

    const int row_dst = item_ct1.get_local_range(2) * item_ct1.get_group(2) +
                        item_ct1.get_local_id(2);

    const uint32_t i3 = row_dst / (ne01 * ne02);
    const uint32_t i2 = (row_dst - i3 * ne01 * ne02) / ne01;
    const uint32_t i1 = row_dst - i3 * ne01 * ne02 - i2 * ne01;

    int idst = i0 + i1 * s1 + i2 * s2 + i3 * s3;
... [abridged: truncated at 24 lines of excerpt] ...
```

**Family fields:** As ROPE-1; YaRN scaling explicit; m-rope sections.

**Annotations:**

- `rope_yarn` (L14–L34): YaRN theta interpolation + ramp + mscale — source-present scaling logic.
- `mrope_sections` struct (L10–L12): per-section rotary dims for m-rope.
- Half-split vs interleaved: same two variants as CUDA.
- Not checked: launch config (`rope_norm_sycl` L301+).

### ROPE-3. llama.cpp WebGPU RoPE (`rope.wgsl`)

**Provenance:** llama-cpp @ `713fee7f` · `ggml/src/ggml-webgpu/wgsl-shaders/rope.wgsl` L89–L160 (`abridged`) · symbols: `freq_factor`, `rotate` · license MIT · language WGSL · backend WebGPU · status verified-source, abridged.

The WebGPU RoPE selects the variant by a `mode` parameter (`is_mrope = bool(params.mode & 8)`, `is_imrope = params.mode == 40`, `is_vision = params.mode == 24` at the excerpt tail) — a single shader dispatches neox/normal/mrope/vision by mode bits. `freq_factor(i)` computes the inverse frequency; `rotate` applies the 2-D rotation.

```wgsl
fn freq_factor(i: u32) -> f32 {
    return src2[params.offset_src2 + i/2];
}

#else
fn freq_factor(i: u32) -> f32 {
    return 1.0f;
}
#endif
#ifdef INPLACE
fn rotate(i_dst0: u32, i_dst1: u32, out0: f32, out1: f32) {
    src0[i_dst0] = DataType(out0);
    src0[i_dst1] = DataType(out1);
}
#else
fn rotate(i_dst0: u32, i_dst1: u32, out0: f32, out1: f32) {
    dst[i_dst0] = DataType(out0);
    dst[i_dst1] = DataType(out1);
}
#endif

fn rope_yarn_ramp(low: f32, high: f32, i: u32) -> f32 {
    let y = (f32(i / 2) - low) / max(0.001f, high - low);
    return 1.0f - min(1.0f, max(0.0f, y));
... [abridged: truncated at 24 lines of excerpt] ...
```

**Family fields:** As ROPE-1; mode-bit variant dispatch; interleaved pairs via `rotate`.

**Annotations:**

- Mode-bit dispatch (mrope/imrope/vision) in one shader.
- `freq_factor` = inverse frequency computation.
- Not checked: full mode table.

### ROPE-4. llama.cpp Metal RoPE (`rope.metal`)

**Provenance:** llama-cpp @ `713fee7f` · `ggml/src/ggml-metal/kernels/rope.metal` L47–L104 (`abridged`) · symbol: `kernel_rope_norm` template · license MIT · language Metal · backend Metal (Apple) · status verified-source, abridged.

Metal RoPE with a templated `kernel_rope_norm` (L48) and a second variant (L105+, likely neox/mrope). Same mathematical structure as the CUDA/SYCL paths; threadgroup indexing maps rows to threads.

```cpp
template<typename T>
kernel void kernel_rope_norm(
        constant ggml_metal_kargs_rope & args,
        device const char * src0,
        device const char * src1,
        device const char * src2,
        device       char * dst,
        ushort  tiitg[[thread_index_in_threadgroup]],
        ushort3 tptg [[threads_per_threadgroup]],
        uint3   tgpig[[threadgroup_position_in_grid]]) {
    const int i3 = tgpig[2];
    const int i2 = tgpig[1];
    const int i1 = tgpig[0];

    float corr_dims[2];
    rope_yarn_corr_dims(args.n_dims, args.n_ctx_orig, args.freq_base, args.beta_fast, args.beta_slow, corr_dims);

    device const int32_t * pos = (device const int32_t *) src1;

    const float theta_base = (float) pos[i2];
    const float inv_ndims = -1.f/args.n_dims;

    float cos_theta;
    float sin_theta;
... [abridged: truncated at 24 lines of excerpt] ...
```

**Family fields:** As ROPE-1; Metal threadgroup mapping.

**Annotations:**

- Template `typename T` for dtype; second kernel variant at L105+.
- Not checked: second variant body.

### ROPE-5. MLX Metal RoPE (`rope.metal`)

**Provenance:** mlx @ `85e9a4ea` · `mlx/backend/metal/kernels/rope.metal` L1–L60 (`abridged`) · license MIT · language Metal · backend Metal (Apple) · status verified-source, abridged.

MLX ships its own RoPE Metal kernel (distinct from llama.cpp's). Recorded so the Metal RoPE row has two independent source implementations. The MLX kernel family also includes `rms_norm.metal`, `softmax.metal`, `gated_delta_update.metal` (excerpted in their families).

```cpp
// Copyright © 2023-2024 Apple Inc.

#include <metal_math>

#include "mlx/backend/metal/kernels/utils.h"

constant bool forward [[function_constant(1)]];
constant bool traditional [[function_constant(2)]];
constant bool hs_transpose [[function_constant(3)]];

template <typename T>
void rope_single_impl(
    const device T* in,
    device T* out,
    constant const int& offset,
    const float inv_freq,
    constant const float& scale,
    constant const int64_t& stride,
    uint2 pos,
    uint2 grid) {
  float L = scale * static_cast<float>(offset);

  // Compute costheta, sintheta
  float theta = L * inv_freq;
... [abridged: truncated at 24 lines of excerpt] ...
```

**Family fields:** As ROPE-1; MLX variant.

**Annotations:**

- Independent MLX implementation; not excerpted in full (file is short).
- Not checked: full body.

### ROPE-6. SGLang Triton m-rope + ERNIE RoPE (`rotary_triton.py`)

**Provenance:** sglang @ `be59d565` · `python/sglang/kernels/ops/attention/rotary_triton.py` L13–L110 (`abridged`) · symbols: `_triton_mrope_forward_fused` (L13), `_triton_ernie45_rope_qk_fused` (L157) · license Apache-2.0 · language Triton Python · backend Triton · status verified-source, abridged.

Two fused Triton RoPE kernels: `_triton_mrope_forward_fused` (multi-dimensional/mrope, fused over Q and K) and `_triton_ernie45_rope_qk_fused` (ERNIE 4.5 RoPE, in-place fused QK). The "fused" in the wrapper names (`triton_mrope_fused`, `triton_ernie45_rope_fused_inplace`) reflects source-level fusion of Q+K rotation in one kernel — verified by the kernel bodies, not names.

```python
def _triton_mrope_forward_fused(
    q_ptr,
    k_ptr,
    cos_sin_cache_ptr,
    positions_ptr,
    q_stride,
    k_stride,
    positions_stride,
    n_qh: tl.constexpr,
    n_kh: tl.constexpr,
    hd: tl.constexpr,
    rd: tl.constexpr,
    pad_n_qh: tl.constexpr,
    pad_n_kh: tl.constexpr,
    pad_hd: tl.constexpr,
    mrope_section_t: tl.constexpr,
    mrope_section_h: tl.constexpr,
    mrope_section_w: tl.constexpr,
    is_interleaved: tl.constexpr,
    is_interleaved_glm: tl.constexpr,
    is_neox_style: tl.constexpr,
    axis_map_ptr,
):
    pid = tl.program_id(0)
... [abridged: truncated at 24 lines of excerpt] ...
```

**Family fields:** Q/K: fused rotation; rotary pairs: head_dim/2; positions: mrope sections; in-place: ernie variant; Triton `tl.load/store`.

**Annotations:**

- `_triton_mrope_forward_fused`: fused m-rope over Q+K.
- `_triton_ernie45_rope_qk_fused`: in-place fused QK rotation (ERNIE-specific).
- Not checked: full kernel bodies.

### ROPE-7. xFormers Triton padded RoPE (`rope_padded_kernels.py`)

**Provenance:** xformers @ `bad12945` · `xformers/ops/_triton/rope_padded_kernels.py` L13–L70 (`abridged`) · symbol: `_rope_padded_kernel` · license BSD-style · language Triton Python · backend Triton · status verified-source, abridged.

A padded RoPE Triton kernel (handles non-power-of-2 head dims by padding the rotary pair indexing). Recorded for the Triton RoPE row; xFormers also ships `rmsnorm_kernels.py` (§NORM) and `tiled_matmul_kernels.py` (§GEMM).

```python
@triton.jit
def _rope_padded_kernel(
    xq,
    xk,
    xv,
    out_q,
    cache_k,
    cache_v,
    seqstartq,
    seqstartk,
    seqlenk,
    theta,
    linear_scale,
    use_dynamic_scaling: tl.constexpr,
    dynamic_old_context_len: tl.constexpr,
    dynamic_scale_factor: tl.constexpr,
    dynamic_low_freq_factor: tl.constexpr,
    dynamic_high_freq_factor: tl.constexpr,
    first_seqpos,
    seqpos,
    k_start: tl.constexpr,
    v_start: tl.constexpr,
    n_groups,
    dim: tl.constexpr,  # dimension of each head
... [abridged: truncated at 24 lines of excerpt] ...
```

**Family fields:** As ROPE-1; padded head-dim handling.

**Annotations:**

- Padded indexing for non-standard head dims.
- Not checked: full body.

### ROPE-8. vLLM rotary position encoding (`pos_encoding_kernels.cu`)

**Provenance:** vllm @ `81132543` · `csrc/pos_encoding_kernels.cu` L77–L160 (`abridged`) · symbols: `rotary_embedding_kernel` (L77), `rotary_embedding_out_kernel` (L239) · license Apache-2.0 · language CUDA C++ · backend CUDA · status verified-source, abridged.

vLLM's RoPE kernel applies rotary embedding to Q (and optionally K) in place or out-of-place (the `_out_` variant), with strided access (`query_stride`, `key_stride` at the excerpt tail). This is the inference-server RoPE; the fused QK-norm+RoPE+cache variant is §MLA-2.

```cuda
__global__ void rotary_embedding_kernel(
    const int64_t* __restrict__ positions,  // [batch_size, seq_len] or
                                            // [num_tokens]
    scalar_t* __restrict__ query,           // [batch_size, seq_len, num_heads,
                                   // head_size] or [num_tokens, num_heads,
                                   // head_size]
    scalar_t* __restrict__ key,  // nullptr or
                                 // [batch_size, seq_len, num_kv_heads,
                                 // head_size] or [num_tokens, num_kv_heads,
                                 // head_size]
    const cache_t* __restrict__ cos_sin_cache,  // [max_position, rot_dim]
    const int rot_dim, const int64_t query_stride, const int64_t key_stride,
    const int64_t head_stride, const int num_heads, const int num_kv_heads,
    const int head_size, const int64_t rope_dim_offset, const bool inverse) {
  const int token_idx = blockIdx.x;
  int64_t pos = positions[token_idx];
  const cache_t* cache_ptr = cos_sin_cache + pos * rot_dim;

  apply_rotary_embedding<scalar_t, cache_t, IS_NEOX>(
      query, key, cache_ptr, head_size, num_heads, num_kv_heads, rot_dim,
      token_idx, query_stride, key_stride, head_stride, rope_dim_offset,
      inverse);
}

... [abridged: truncated at 24 lines of excerpt] ...
```

**Family fields:** Q/K: in-place or out-of-place; rotary pairs: head_dim/2; positions: position ids; scaling: none beyond theta; strides: explicit.

**Annotations:**

- In-place vs out-of-place: two kernel variants.
- Strided Q/K access for packed layouts.
- Not checked: full body, partial-rotary handling.

### ROPE-9. llama.cpp Vulkan + OpenCL RoPE

**Provenance:** llama-cpp @ `713fee7f` · `ggml/src/ggml-vulkan/vulkan-shaders/rope_neox.comp` L6–L17 + `rope_funcs.glsl` L76–L116 (`rope_neox`) + `ggml/src/ggml-opencl/kernels/rope.cl` L45–L100 (`kernel_rope_norm_f32`) (`abridged`) · license MIT · languages SPIR-V GLSL / OpenCL C · backends Vulkan / OpenCL · status verified-source, abridged.

The Vulkan RoPE uses a `.comp` wrapper + `rope_funcs.glsl` shared function library (`rope_neox`, `rope_norm`, `rope_multi`, `rope_vision` all defined in the .glsl); the OpenCL kernel (`rope.cl`) implements `kernel_rope_norm_f32`. Same variant family as CUDA/SYCL.

```c
void rope_neox(const uint i0, const uint i1, const uint i2, const uint i3, rope_params p) {
    if (i0 >= p.ne00) {
        return;
    }

    uint idst = i0/2 + i1 * p.nb11 + i2 * p.nb12 + i3 * p.nb13;
    const uint ix = rope_a_coord(i0/2, i1, i2, i3, p);

    // Fusion optimization: ROPE + VIEW + SET_ROWS.
    // The rope output is viewed as a 1D tensor and offset based on a row index in rope_data_i.
    if (p.set_rows_stride != 0) {
        idst = i1*p.nb11 + i0/2;
        idst += rope_data_i[i2].x * p.set_rows_stride;
    }
    idst += p.d_offset;

    if (i0 < p.n_offs || i0 >= p.n_offs + p.n_dims) {
        rope_data_d[idst + i0/2 + 0] = ROPE_D_TYPE(rope_data_a[ix + i0/2 + 0]);
        rope_data_d[idst + i0/2 + 1] = ROPE_D_TYPE(rope_data_a[ix + i0/2 + 1]);

        return;
    }

    const uint iw = i0 - p.n_offs; // relative idx
... [abridged: truncated at 24 lines of excerpt] ...
```

**Family fields:** As ROPE-1; Vulkan/OpenCL variants.

**Annotations:**

- Vulkan: `rope_funcs.glsl` holds all four variants; `.comp` files are thin wrappers.
- OpenCL: `rope.cl` norm variant.
- Not checked: OpenCL neox/mrope variants.

### ROPE-10. llama.cpp `add-id` (RoPE position-id add) — long tail

**Provenance:** llama-cpp @ `713fee7f` · `ggml/src/ggml-cuda/add-id.cu` + `ggml/src/ggml-sycl/add-id.cpp` + `ggml/src/ggml-opencl/kernels/add_id.cl` + `ggml/src/ggml-vulkan/vulkan-shaders/add_id.comp` (inventory; not excerpted — `not-checked`) · license MIT · languages CUDA/SYCL/OpenCL/SPIR-V · status verified-source (files exist); bodies not excerpted.

The `add-id` kernel family (README long-tail list `add_id`, `add-id`) adds position ids for RoPE across four backends. Recorded as inventory evidence; the RoPE variants above carry the rotation math.

*No code block — see notes.*

**Family fields:** Position-id add for RoPE; four backends.

**Annotations:**

- Inventory is the evidence; kernels.md records `add-id.cpp` under SYCL RoPE.
- Not checked: bodies.


## RMSNorm / LayerNorm

Canonical row: [`kernels.md` § RMSNorm / LayerNorm](kernels.md). Per-row reductions with scale (+bias/residual), in-place and out-of-place, fused and unfused. Source-present across CUDA, SYCL, Vulkan, OpenCL, Metal, WebGPU, Triton (xformers/vllm), CPU, and the Ascend ACLNN fused `add_rms_norm_quant` vendor primitive.

### NORM-1. llama.cpp CUDA RMSNorm / LayerNorm (`norm.cu`)

**Provenance:** llama-cpp @ `713fee7f` · `ggml/src/ggml-cuda/norm.cu` L127–L210 (`rms_norm_f32`, abridged) + L6 (`norm_f32`) + L66 (`group_norm_f32`) + L273 (`rms_norm_back_f32`) · license MIT · language CUDA C++ · backend CUDA · status verified-source, abridged.

Four norm kernels in one file: `norm_f32` (LayerNorm-style: mean+var), `group_norm_f32`, `rms_norm_f32` (RMS: sum-of-squares reduction, no mean subtraction), `rms_norm_back_f32` (backward). The reduction is a warp/block tree reduce over the row; the scale (`w`) is applied after normalization. The SYCL twin (`norm.cpp`, §NORM-2) and the WebGPU `rms_norm_mul.wgsl` (§NORM-6) implement the same RMS reduction.

```cuda
static __global__ void rms_norm_f32(const T *     x,
                                    T *           dst,
                                    const int     ncols,
                                    const int     nchannels,
                                    const int     nsamples,
                                    const int64_t stride_row,
                                    const int64_t stride_channel,
                                    const int64_t stride_sample,
                                    const float   eps,
                                    const float * mul                  = nullptr,
                                    const int64_t mul_stride_row       = 0,
                                    const int64_t mul_stride_channel   = 0,
                                    const int64_t mul_stride_sample    = 0,
                                    const uint3   mul_ncols_packed     = make_uint3(0, 0, 0),
                                    const uint3   mul_nrows_packed     = make_uint3(0, 0, 0),
                                    const uint3   mul_nchannels_packed = make_uint3(0, 0, 0),
                                    const uint3   mul_nsamples_packed  = make_uint3(0, 0, 0),
                                    const T_add * add                  = nullptr,
                                    const int64_t add_stride_row       = 0,
                                    const int64_t add_stride_channel   = 0,
                                    const int64_t add_stride_sample    = 0,
                                    const uint3   add_ncols_packed     = make_uint3(0, 0, 0),
                                    const uint3   add_nrows_packed     = make_uint3(0, 0, 0),
                                    const uint3   add_nchannels_packed = make_uint3(0, 0, 0),
... [abridged: truncated at 24 lines of excerpt] ...
```

**Family fields:** Per-row reduction: sum-of-squares (RMS) / mean+var (LayerNorm); scale: weight vector; bias/residual: graph-level; in-place: aliasing possible; reduction width: ncols.

**Annotations:**

- `rms_norm_f32`: sum-of-squares → rsqrt → scale by weight; no mean subtraction (vs LayerNorm).
- Reduction: warp/block tree reduce over `ncols`.
- In-place/out-of-place: `dst` separate from `x` in signature (graph decides aliasing).
- Not checked: backward kernel, fused residual variants.

### NORM-2. llama.cpp SYCL norm (`norm.cpp`)

**Provenance:** llama-cpp @ `713fee7f` · `ggml/src/ggml-sycl/norm.cpp` L150–L230 (`rms_norm_f32`, abridged) + L7 (`norm_f32`) + L62 (`group_norm_f32`) + L276 (`l2_norm_f32`) · license MIT · language SYCL · backend SYCL · status verified-source, abridged.

The SYCL norm family mirrors the CUDA one and adds `l2_norm_f32`. Same reduction structure; SYCL workgroup mapping in `norm_f32_sycl` (L305+).

```cpp
static void rms_norm_f32(const float* x, float* dst, const int ncols,
    const int64_t src_stride_col, const int64_t src_stride_row, const int64_t src_stride_channel, const int64_t src_stride_sample,
    const int64_t dst_stride_col, const int64_t dst_stride_row, const int64_t dst_stride_channel, const int64_t dst_stride_sample,
    const float eps, const sycl::nd_item<3>& item_ct1, float* s_sum, int block_size,
    const float* mul = nullptr, const int64_t mul_stride_row = 0, const int64_t mul_stride_channel = 0,
    const int64_t mul_stride_sample = 0, const int mul_nrows = 0, const int mul_nchannels = 0, const int mul_nsamples = 0,
    const float* add = nullptr, const int64_t add_stride_row = 0, const int64_t add_stride_channel = 0,
    const int64_t add_stride_sample = 0, const int add_nrows = 0, const int add_nchannels = 0, const int add_nsamples = 0,
    const float scale_mul = 1.0f) {

    static_assert(!do_add || do_multiply, "fusing add is not supported without multiplying");

    const int sample  = item_ct1.get_group(0);
    const int channel = item_ct1.get_group(1);
    const int row     = item_ct1.get_group(2);

    const int nthreads = item_ct1.get_local_range(2);

    const int tid = item_ct1.get_local_id(2);
    const int nwarps = nthreads / WARP_SIZE;

    const auto src_offset = calculate_offset<3>({src_stride_sample, src_stride_channel, src_stride_row}, {sample, channel, row});
    const auto dst_offset = calculate_offset<3>({dst_stride_sample, dst_stride_channel, dst_stride_row}, {sample, channel, row});

... [abridged: truncated at 24 lines of excerpt] ...
```

**Family fields:** As NORM-1; SYCL workgroup mapping.

**Annotations:**

- Same RMS reduction as CUDA; adds l2_norm.
- Not checked: launch config.

### NORM-3. vLLM RMSNorm / LayerNorm (`layernorm_kernels.cu` + `layernorm_quant_kernels.cu`)

**Provenance:** vllm @ `81132543` · `csrc/layernorm_kernels.cu` L15–L90 (`rms_norm_kernel`, abridged) · license Apache-2.0 · language CUDA C++ · backend CUDA · status verified-source, abridged.

vLLM ships both `layernorm_kernels.cu` (rms_norm_kernel L15, plus type-converting variants at L108/L181) and `layernorm_quant_kernels.cu` (fused norm+quantization — the "norm + quantization" fusion point; see §FUSE). The fused norm+quant kernel is source fusion: normalization and FP8/INT8 quantization in one pass.

```cuda
__global__ void rms_norm_kernel(
    scalar_t* __restrict__ out,           // [..., hidden_size]
    const scalar_t* __restrict__ input,   // [..., hidden_size]
    const int64_t input_stride_d2,        // input.stride(-2)
    const int64_t input_stride_d3,        // input.stride(-3)
    const int64_t input_stride_d4,        // input.stride(-4)
    const int64_t input_shape_d2,         // input.size(-2)
    const int64_t input_shape_d3,         // input.size(-3)
    const scalar_t* __restrict__ weight,  // [hidden_size] or
                                          // [num_groups, hidden_size];
                                          // null if !HasWeight
    const int64_t weight_stride,          // 0 or weight.stride(0)
    const float epsilon, const int num_tokens, const int hidden_size) {
  __shared__ float s_variance;
  float variance = 0.0f;
  const scalar_t* input_row;
  const scalar_t* weight_row;
  if constexpr (NUM_DIMS == 2) {
    // 2D for layernorm normal case [batch_size, hidden]
    input_row = input + blockIdx.x * input_stride_d2;
    weight_row = weight + blockIdx.x * weight_stride;
  } else if constexpr (NUM_DIMS == 3) {
    // 3D for q/k norm [batch_size, num_heads, head_size]
    int batch_idx = blockIdx.x / input_shape_d2;
... [abridged: truncated at 24 lines of excerpt] ...
```

**Family fields:** Per-row reduction; scale+bias; fused norm+quant variant exists.

**Annotations:**

- `rms_norm_kernel` + type-converting variants (L108/L181) handle dtype conversion during norm.
- `layernorm_quant_kernels.cu` = fused norm+quant (§FUSE-5).
- Not checked: quant kernel body.

### NORM-4. xFormers Triton RMSNorm (`rmsnorm_kernels.py`)

**Provenance:** xformers @ `bad12945` · `xformers/ops/_triton/rmsnorm_kernels.py` L14–L60 (`abridged`) · symbol: `_rms_norm_kernel` · license BSD-style · language Triton Python · backend Triton · status verified-source, abridged.

A Triton RMSNorm: per-row sum-of-squares reduction (`tl.sum` over BLOCK_SIZE), rsqrt, weight multiply, with `INCLUDE_WEIGHT` constexpr toggling the weight. The row index is cast to int64 (`tl.program_id(0).to(tl.int64)`) for large tensors. Recorded for the Triton norm row.

```python
@triton.jit
def _rms_norm_kernel(
    x_ptr,
    h1_ptr,
    w_ptr,
    eps,
    stride,
    N_COLS: tl.constexpr,
    BLOCK_SIZE: tl.constexpr,
    INCLUDE_WEIGHT: tl.constexpr,
):
    row = tl.program_id(0).to(tl.int64)
    x_ptr += row * stride
    h1_ptr += row * stride

    _mean = tl.zeros([BLOCK_SIZE], dtype=tl.float32)
    for offset in range(0, N_COLS, BLOCK_SIZE):
        cols = offset + tl.arange(0, BLOCK_SIZE)
        a = tl.load(
            x_ptr + cols, mask=cols < N_COLS, other=0.0, eviction_policy="evict_last"
        ).to(tl.float32)
        _mean += a * a
    rstd = rsqrt((tl.sum(_mean, axis=0) / N_COLS) + eps)
    for offset in range(0, N_COLS, BLOCK_SIZE):
... [abridged: truncated at 24 lines of excerpt] ...
```

**Family fields:** Per-row reduction; Triton `tl.sum`; weight toggle constexpr.

**Annotations:**

- `tl.sum(gate, axis=0)` style reduction; BLOCK_SIZE constexpr.
- int64 row index for large tensors.
- Not checked: full body.

### NORM-5. vLLM Triton fused pre-FC norms (`fused_pre_fc_norms.py`)

**Provenance:** vllm @ `81132543` · `vllm/kernels/triton/fused_pre_fc_norms.py` L9–L47 (`abridged`) · symbols: `_gemma_rms_norm` (L10), `_fused_pre_fc_norms_kernel` (L19), `_fused_pre_fc_norms_split_kernel` (L78) · license Apache-2.0 · language Triton Python · backend Triton · status verified-source, abridged.

A source-fused norm: multiple pre-FC normalization passes fused into one kernel (the Gemma RMSNorm variant at L10 suggests a model-specific fusion). The "fused" name is backed by the kernel bodies (norm math inline). The sibling `fused_sigmoid_gate_mul.py` (§ACT-5) is another vLLM Triton fusion.

```python
@triton.jit
def _gemma_rms_norm(x, w, eps, HIDDEN_SIZE: tl.constexpr):
    x = x.to(tl.float32)
    mean_sq = tl.sum(x * x, axis=0) / HIDDEN_SIZE
    rrms = tl.rsqrt(mean_sq + eps)
    w = w.to(tl.float32) + 1.0
    return (x * rrms) * w


@triton.jit
def _fused_pre_fc_norms_kernel(
    embeds_ptr,
    embeds_stride,
    hidden_ptr,
    hidden_stride,
    emb_w_ptr,
    hid_w_ptr,
    eps,
    out_ptr,
    out_stride,
    H: tl.constexpr,
    BLOCK: tl.constexpr,
):
    tok = tl.program_id(0)
... [abridged: truncated at 24 lines of excerpt] ...
```

**Family fields:** Fused pre-FC norms; Triton; model-specific variants.

**Annotations:**

- `_gemma_rms_norm` = model-specific norm variant fused inline.
- Split kernel variant (L78) for large hidden sizes.
- Not checked: full bodies.

### NORM-6. llama.cpp WebGPU RMSNorm+mul (`rms_norm_mul.wgsl`)

**Provenance:** llama-cpp @ `713fee7f` · `ggml/src/ggml-webgpu/wgsl-shaders/rms_norm_mul.wgsl` L1–L60 (`abridged`) · symbol: `update` (multiple overloads) · license MIT · language WGSL · backend WebGPU · status verified-source, abridged.

The WebGPU RMSNorm fuses the normalization with a downstream multiply (`rms_norm_mul`): the `update` function overloads apply scale/mul per element. The `row_norm.wgsl` and `group_norm.wgsl` siblings complete the family. kernels.md records `rms_norm_mul.wgsl`, `row_norm.wgsl`, `group_norm.wgsl` under WebGPU norms.

```wgsl
#ifdef OVERLAP

@group(0) @binding(0)
var<storage, read_write> rn_src: array<f32>;

@group(0) @binding(1)
var<storage, read_write> mul_src: array<f32>;

@group(0) @binding(2)
var<uniform> params: Params;

fn update(rn_src_offset: u32, dst_offset: u32, scale: f32, mul_src_offset: u32) {
    mul_src[dst_offset] = scale * rn_src[rn_src_offset] * mul_src[mul_src_offset];
}

#elif INPLACE

@group(0) @binding(0)
var<storage, read_write> rn_src: array<f32>;

@group(0) @binding(1)
var<storage, read_write> mul_src: array<f32>;

@group(0) @binding(2)
... [abridged: truncated at 24 lines of excerpt] ...
```

**Family fields:** Fused RMSNorm+mul; WGSL workgroup reduction.

**Annotations:**

- Fused norm+mul (the "mul" in the filename is source-present via the `update` overloads).
- Sibling row_norm/group_norm shaders.
- Not checked: full bodies.

### NORM-7. MLX Metal RMSNorm + LayerNorm

**Provenance:** mlx @ `85e9a4ea` · `mlx/backend/metal/kernels/rms_norm.metal` + `layer_norm.metal` (inventory; not excerpted — `not-checked`) · license MIT · language Metal · backend Metal (Apple) · status verified-source (files exist); bodies not excerpted.

MLX ships separate `rms_norm.metal` and `layer_norm.metal` kernels. Recorded as inventory evidence for the Metal norm row.

*No code block — see notes.*

**Family fields:** Per-row reduction; Metal; RMS + LayerNorm separate kernels.

**Annotations:**

- Inventory is the evidence.
- Not checked: bodies.

### NORM-8. ThunderKittens LayerNorm (`layernorm.cu`)

**Provenance:** thunderkittens @ `67845f5f` · `kernels/layernorm/layernorm.cu` L1–L60 (`abridged`) · license MIT · language CUDA C++ (TK tile DSL) · backend CUDA · status verified-source, abridged.

ThunderKittens expresses LayerNorm with its tile abstraction (`rt_fl`, `sv_fl` register/shared tiles, warp-level reduction). The TK kernel family also includes `rotary.cu` (§ROPE-TK), `linear_attention.cu` + `mamba2.cu` (§LIN), and GEMM kernels (§GEMM). Recorded for the CUDA tile-DSL norm row.

```cuda
#include "kittens.cuh"
#include <cooperative_groups.h>
#include <curand_kernel.h>
#include <cuda/semaphore>
#include <cuda/pipeline>
#include <tuple>

#ifdef TORCH_COMPILE
#define TK_COMPILE_FUSED_LAYERNORM
#endif

static constexpr int NUM_WORKERS = (2);
static constexpr int NUM_THREADS = (NUM_WORKERS*kittens::WARP_THREADS);

using namespace kittens;

template<kittens::ducks::rv::all T>
__device__ void dropout_mask(T &dst, float keep_prob) {
    unsigned long long seed = 0;
    const int idx = blockIdx.x * blockDim.x + threadIdx.x;
    curandStatePhilox4_32_10_t state;
    curand_init(seed, idx, 0, &state);

    #pragma unroll
... [abridged: truncated at 24 lines of excerpt] ...
```

**Family fields:** Per-row reduction; TK tile DSL; warp reduction.

**Annotations:**

- TK tile primitives (`rt_fl<16, headdim>` etc.) for the reduction.
- Not checked: full body.

### NORM-9. Ascend ACLNN fused add+RMSNorm+quant (vendor primitive)

**Provenance:** ascend-pytorch @ `4e0f0de2` · `fxrt/fxrt/src/ops/ascend/aclnn/aclnn_add_rms_norm_quant_v2.cpp` L90–L140 (`abridged`) · symbol: `AclnnAddRmsNormQuantV2::Launch` · license Apache-2.0-style · language C++ (ACLNN wrapper) · backend NPU/Ascend (CANN) · status verified-source (wrapper); underlying ACLNN kernel is vendor binary (`not-checked`).

The Ascend backend exposes a vendor-fused `add + RMSNorm + quantize` op (`aclnnAddRmsNormQuantV2`) through a C++ wrapper that marshals tensors to ACLNN and launches. This is vendor-primitive fusion: the fusion happens inside the CANN library, not in source-visible kernel code. The wrapper documents the parameter order and optional tensors (scales2, zeroPoints, beta) — source-present evidence of the fused op's interface.

```cpp
      (*outputTuple)[kXOutIdx]->ToTensor(),
      nullptr);

  return SUCCESS;
}

OpsErrorCode AclnnAddRmsNormQuantV2::Launch(
    const std::vector<const ir::Value*>& input,
    void* workspace,
    size_t workspaceSize,
    ir::Value* output,
    void* stream) {
  auto& outputTuple = output->ToTuple();

  // Parameter order must match CalcWorkspace and ACLNN aclnnAddRmsNormQuantV2 interface
  executor_->Launch(
      workspace,
      workspaceSize,
      stream,
      input[kX1Idx]->ToTensor(),
      input[kX2Idx]->ToTensor(),
      input[kGammaIdx]->ToTensor(),
      input[kScales1Idx]->ToTensor(),
      // Optional parameters order: scales2, zeroPoints1, zeroPoints2, beta
... [abridged: truncated at 24 lines of excerpt] ...
```

**Family fields:** Fused add+RMSNorm+quant (vendor); NPU; ACLNN primitive.

**Annotations:**

- Wrapper marshals inputs to `aclnnAddRmsNormQuantV2`; fusion is vendor-internal.
- Optional tensors (scales2/zeroPoints/beta) documented in source.
- Not checked: ACLNN kernel binary.

### NORM-10. llama.cpp Vulkan / OpenCL norm

**Provenance:** llama-cpp @ `713fee7f` · `ggml/src/ggml-vulkan/vulkan-shaders/rms_norm.comp` L204–L234 + `rms_norm_partials.comp` + `rms_norm_back.comp` + `ggml/src/ggml-opencl/kernels/rms_norm.cl` L30–L80 (`abridged`) · license MIT · languages SPIR-V GLSL / OpenCL C · backends Vulkan / OpenCL · status verified-source, abridged.

Vulkan RMSNorm uses a main shader + partials (multi-pass reduction for long rows) + backward; OpenCL has `rms_norm.cl` + `l2_norm.cl` + `group_norm.cl`. Same reduction family as CUDA/SYCL.

```c
void main() {
#if RMS_NORM_ROPE_FUSION
    const uint num_blocks = (p.ne00 + BLOCK_SIZE - 1) / BLOCK_SIZE;
    rms_norm(num_blocks);
#else
    // instantiate the rms_norm function for several different
    // dimensions, to allow loop unrolling
    uint num_blocks = (p.ne00 + BLOCK_SIZE - 1) / BLOCK_SIZE;
    if (!UNROLL || num_blocks > 32) {
        rms_norm(num_blocks);
    } else if (num_blocks > 16) {
        rms_norm(32);
    } else if (num_blocks > 12) {
        rms_norm(16);
    } else if (num_blocks > 10) {
        rms_norm(12);
    } else if (num_blocks > 8) {
        rms_norm(10);
    } else if (num_blocks > 4) {
        rms_norm(8);
    } else if (num_blocks == 4) {
        rms_norm(4);
    } else if (num_blocks == 3) {
        rms_norm(3);
... [abridged: truncated at 24 lines of excerpt] ...
```

**Family fields:** Per-row reduction; Vulkan multi-pass + OpenCL variants.

**Annotations:**

- Vulkan partials shader = multi-pass reduction for long rows.
- OpenCL rms_norm/l2_norm/group_norm family.
- Not checked: full bodies.


## GeGLU / SiLU / GLU activations

Canonical row: [`kernels.md` § GeGLU / SiLU / GLU](kernels.md). Gated activations (silu/gelu/reglu/glu/swiglu) appear as: llama.cpp `unary.cu` (`unary_gated_op_kernel`, `swiglu_oai_kernel`, `swiglu_clamp_kernel`) + WebGPU `glu.wgsl`; vLLM `activation_kernels.cu` (`act_and_mul_kernel`) + Triton (`fused_sigmoid_gate_mul.py`, `activation.py`); Triton `triton_kernels/swiglu.py`; the gate/up/GLU triple fusion in llama.cpp `fusion.cu` (§FUSE-1); and the DeepGEMM SwiGLU-epilogue GEMM (§FUSE-4).

### ACT-1. llama.cpp CUDA gated activation (`unary_gated_op_kernel`, `swiglu_oai_kernel`, `swiglu_clamp_kernel`)

**Provenance:** llama-cpp @ `713fee7f` · `ggml/src/ggml-cuda/unary.cu` L307–L360 (`unary_gated_op_kernel`, abridged) + L416–L470 (`swiglu_oai_kernel`) + L486 (`swiglu_clamp_kernel`) + L118 (`unary_op_kernel`) · license MIT · language CUDA C++ · backend CUDA · status verified-source, abridged.

The gated activation kernels compute `dst = silu(gate) * up` (and OAI/clamp variants) elementwise over the gated dimension. `unary_gated_op_kernel` takes two inputs (x, g) and produces the product; `swiglu_oai_kernel` adds alpha/limit clamping (OAI = OpenAI-style clamped SwiGLU); `swiglu_clamp_kernel` is the clamped variant. The host dispatch (`ggml_cuda_op_reglu` L393, `ggml_cuda_op_silu` L229) selects per op. This is the source-present evidence for GLU/SwiGLU/RegLU as elementwise kernels (the fused gate/up/GLU *triple* is §FUSE-1).

```cuda
static __global__ void unary_gated_op_kernel(const T * x, const T * g, T * dst, const int64_t k, const int64_t n, const int64_t o0, const int64_t o1) {
    ggml_cuda_pdl_lc();
    const int64_t i = int64_t(blockDim.x)*blockIdx.x + threadIdx.x;

    if (i >= k) {
        return;
    }

    // perform base op and multiply with gate (either offset in same tensor or a separate one)
    const int64_t j0 = (i / n) * o0 + (i % n);
    const int64_t j1 = o0 == o1 ? j0 : (i / n) * o1 + (i % n);

    ggml_cuda_pdl_sync();
    dst[i] = ggml_cuda_cast<T>(op(ggml_cuda_cast<float>(x[j0])) * ggml_cuda_cast<float>(g[j1]));
}

template <float (*op)(float), typename T>
static void unary_gated_cuda(const T * x, const T * g, T * dst, const int64_t k, const int64_t n, const int64_t o0, const int64_t o1, cudaStream_t stream) {
    const int64_t num_blocks = (k + CUDA_GLU_BLOCK_SIZE - 1) / CUDA_GLU_BLOCK_SIZE;
    const ggml_cuda_kernel_launch_params launch_params = ggml_cuda_kernel_launch_params((dim3)num_blocks, CUDA_GLU_BLOCK_SIZE, 0, stream);
    ggml_cuda_kernel_launch(unary_gated_op_kernel<op, T>, launch_params, x, g, dst, k, n, o0, o1);
}

template <float (*op)(float)>
... [abridged: truncated at 24 lines of excerpt] ...
```

**Family fields:** Gated activation: silu(gate)*up; elementwise; clamp variants; two-input (gate, up).

**Annotations:**

- `unary_gated_op_kernel(x, g, dst)`: gated product elementwise.
- `swiglu_oai_kernel(..., alpha, limit)`: clamped SwiGLU (OAI variant).
- Host dispatch selects op (`ggml_cuda_op_silu`, `ggml_cuda_op_reglu`).
- Not checked: clamp kernel body.

### ACT-2. vLLM CUDA activation (`act_and_mul_kernel`)

**Provenance:** vllm @ `81132543` · `csrc/activation_kernels.cu` L110–L180 (`abridged`) · symbol: `act_and_mul_kernel` · license Apache-2.0 · language CUDA C++ · backend CUDA · status verified-source, abridged.

vLLM's fused activation-and-multiply kernel: computes `act(x_gate) * x_up` in one pass (the "activation + GEMM epilogue" family at the elementwise level). The Triton sibling `vllm/kernels/triton/activation.py` (`_gelu_and_mul_sparse_kernel`) shows a sparse GELU variant with mean/variance normalization inline. Recorded for the CUDA + Triton activation rows.

```cuda
__global__ void act_and_mul_kernel(
    scalar_t* __restrict__ out,          // [..., d]
    const scalar_t* __restrict__ input,  // [..., 2, d]
    const int d, const float limit, const float alpha, const float beta) {
  const int64_t token_idx = blockIdx.x;
  const scalar_t* x_ptr = input + token_idx * 2 * d;
  const scalar_t* y_ptr = x_ptr + d;
  scalar_t* out_ptr = out + token_idx * d;

  if constexpr (use_vec) {
    using cuda_t = typename CUDATypeConverter<scalar_t>::Type;
    using pvec_t = PackedVec<cuda_t, use_256b>;

    const pvec_t* x_vec = reinterpret_cast<const pvec_t*>(x_ptr);
    const pvec_t* y_vec = reinterpret_cast<const pvec_t*>(y_ptr);
    pvec_t* out_vec = reinterpret_cast<pvec_t*>(out_ptr);
    const int num_vecs = d / 2 / pvec_t::NUM_ELTS;

    for (int i = threadIdx.x; i < num_vecs; i += blockDim.x) {
      pvec_t x, y;
      if constexpr (use_256b) {
        ld256(x, &x_vec[i]);
        ld256(y, &y_vec[i]);
      } else {
... [abridged: truncated at 24 lines of excerpt] ...
```

**Family fields:** Fused act+mul; elementwise; CUDA + Triton variants.

**Annotations:**

- `act_and_mul_kernel`: act(gate)*up fused elementwise.
- Triton sparse GELU variant normalizes gate inline (mean/var) — source fusion of norm+activation.
- Not checked: full bodies.

### ACT-3. Triton SwiGLU (`triton_kernels/swiglu.py`)

**Provenance:** triton @ `a75aa4e5` · `python/triton_kernels/triton_kernels/swiglu_details/_swiglu.py` L15–L80 (`abridged`) · symbol: `clip`, swiglu kernel · license MIT · language Triton Python · backend Triton · status verified-source, abridged.

The `triton_kernels` SwiGLU with alpha/limit clamping (`clip(x, limit, clip_lower)` at L7). The host wrapper (`swiglu.py` L28/L85) supports routing data (MoE) — the activation can be fused with routing. Recorded for the Triton activation row.

```python
@triton.jit
def thread_local_absmax(x, BLOCK_SIZE: tl.constexpr, NUM_THREADS: tl.constexpr):
    return tl.max(tl.reshape(tl.abs(x), [NUM_THREADS, BLOCK_SIZE // NUM_THREADS]), axis=1)


def swiglu_repr(specialization):
    signature = specialization.signature
    constants = specialization.constants
    convert_dtype = lambda dtype: "mxfp4" if "u8" in dtype else dtype
    dtypes = "x".join([convert_dtype(f"{signature[i][1:]}") for i in ["Out", "A"]])
    blocks = "x".join([f"{constants[i]}" for i in ["BLOCK_M", "BLOCK_N"]])
    return f"_swiglu_{dtypes}_{blocks}"


def swiglu_launch_metadata(grid, kernel, args):
    M, N = args["M"], args["N"]
    ret = dict()
    ret["name"] = f"{kernel.name} [M = {M}, N = {N}]"
    A, Out = args["A"], args["Out"]
    ret["bytes"] = Out.numel() * Out.element_size() + A.numel() * A.element_size()
    return ret


@triton.jit
... [abridged: truncated at 24 lines of excerpt] ...
```

**Family fields:** SwiGLU; clamped; Triton; MoE-routing aware.

**Annotations:**

- Clamped SwiGLU (`clip` with limit).
- Routing-data support (MoE-aware).
- Not checked: full body.

### ACT-4. vLLM Triton fused sigmoid gate mul (`fused_sigmoid_gate_mul.py`)

**Provenance:** vllm @ `81132543` · `vllm/kernels/triton/fused_sigmoid_gate_mul.py` L11–L42 (`abridged`) · symbol: `_fused_sigmoid_gate_mul_kernel` · license Apache-2.0 · language Triton Python · backend Triton · status verified-source.

A fused sigmoid-gate-multiply kernel (the README long-tail name `fused_sigmoid_gate_mul` is a real source symbol here). Computes `sigmoid(gate) * x` fused. Recorded because the README explicitly lists this name; the fusion is source-present (one kernel).

```python
@triton.jit
def _fused_sigmoid_gate_mul_kernel(
    x_ptr,
    gate_ptr,
    out_ptr,
    scale_ptr,
    hidden,
    x_stride_t,
    gate_stride_t,
    out_stride_t,
    BLOCK: tl.constexpr,
    QUANT_FP8: tl.constexpr,
):
    row = tl.program_id(0).to(tl.int64)
    offs = tl.program_id(1) * BLOCK + tl.arange(0, BLOCK)
    mask = offs < hidden

    x = tl.load(x_ptr + row * x_stride_t + offs, mask=mask, other=0.0)
    g = tl.load(gate_ptr + row * gate_stride_t + offs, mask=mask, other=0.0)
    out = x.to(tl.float32) * tl.sigmoid(g.to(tl.float32))
    if QUANT_FP8:
        # Static FP8 from the rounded product, like scaled_fp8_quant.
        out = out.to(x_ptr.dtype.element_ty).to(tl.float32)
        out = tl.clamp(out * tl.math.div_rn(1.0, tl.load(scale_ptr)), -448.0, 448.0)
... [abridged: truncated at 24 lines of excerpt] ...
```

**Family fields:** Fused sigmoid gate mul; Triton; elementwise.

**Annotations:**

- Single fused kernel: sigmoid(gate)*x.
- Source-present fusion (not name-inferred).

### ACT-5. llama.cpp WebGPU GLU + Metal unary

**Provenance:** llama-cpp @ `713fee7f` · `ggml/src/ggml-webgpu/wgsl-shaders/glu.wgsl` + `ggml/src/ggml-metal/kernels/unary.metal` (inventory; not excerpted — `not-checked`) · license MIT · languages WGSL / Metal · backends WebGPU / Metal · status verified-source (files exist); bodies not excerpted.

The WebGPU `glu.wgsl` and Metal `unary.metal` carry the gated/unary activation family for those backends. Recorded as inventory evidence; kernels.md records `glu.wgsl`, `unary.wgsl` under WebGPU GeGLU/SiLU.

*No code block — see notes.*

**Family fields:** Gated activation; WebGPU + Metal.

**Annotations:**

- Inventory is the evidence.
- Not checked: bodies.


## Softmax

Canonical row: [`kernels.md` § Softmax](kernels.md). Numerically stable max + exp + reduction + normalization, masked/scaled/causal variants, fused softmax+top-k. Source-present across CUDA, SYCL, Vulkan, OpenCL, Metal, WebGPU, Triton, and PyTorch CUDA (`SoftMax.cu`).

### SM-1. llama.cpp CUDA softmax (`soft_max_f32` + parallel variant)

**Provenance:** llama-cpp @ `713fee7f` · `ggml/src/ggml-cuda/softmax.cu` L55–L147 (`soft_max_f32`, abridged) + L148 (`soft_max_f32_short`) + L423 (`soft_max_f32_parallelize_cols`) · license MIT · language CUDA C++ · backend CUDA · status verified-source, abridged.

Three softmax kernels: `soft_max_f32` (main), `soft_max_f32_short` (short rows), `soft_max_f32_parallelize_cols` (long rows split across columns). The numerically stable recurrence (running max, then exp-sum, then normalize) is the same family as the attention online softmax. The SYCL twin (`softmax.cpp`) and WebGPU `soft_max.wgsl` (§SM-5) mirror it.

```cuda
static __global__ void soft_max_f32(
        const float * x, const T * mask, const float * sinks, float * dst, const soft_max_params p) {
    const int ncols = ncols_template == 0 ? p.ncols : ncols_template;

    const int tid  = threadIdx.x;

    const int64_t i03 = blockIdx.z;
    const int64_t i02 = blockIdx.y;
    const int64_t i01 = blockIdx.x;

    //TODO: noncontigous inputs/outputs
    const int rowx = blockIdx.x + blockIdx.y * gridDim.x + blockIdx.z * gridDim.x * gridDim.y;

    const int64_t i11 = i01;
    const int64_t i12 = i02 % p.ne12;
    const int64_t i13 = i03 % p.ne13;

    x    += int64_t(rowx)*ncols;
    mask += (i11*p.nb11 + i12*p.nb12 + i13*p.nb13) / sizeof(T) * (mask != nullptr);
    dst  += int64_t(rowx)*ncols;

    const int block_size = block_size_template == 0 ? blockDim.x : block_size_template;

    const float slope = get_alibi_slope(p.max_bias, i02, p.n_head_log2, p.m0, p.m1);
... [abridged: truncated at 24 lines of excerpt] ...
```

**Family fields:** Row softmax; max+exp+sum+normalize; row-length variants.

**Annotations:**

- Numerically stable: max subtraction before exp.
- Three variants for row-length regimes.
- Not checked: backward kernel (`soft_max_back_f32` L370).

### SM-2. PyTorch CUDA softmax (`SoftMax.cu` — `cunn_SoftMaxForward`)

**Provenance:** pytorch @ `80de7d11` · `aten/src/ATen/native/cuda/SoftMax.cu` L762–L830 (`abridged`) · symbol: `cunn_SoftMaxForward` · license BSD-style · language CUDA C++ · backend CUDA · status verified-source, abridged.

PyTorch's hand-written CUDA softmax (one block per batch sample, shared-memory reduction). The `PersistentSoftmax.cuh` header holds the persistent variant. This is the framework-level softmax that torch.softmax/torch.nn.Softmax dispatch to on CUDA; the attention online softmax (ATT-1) is a different, fused-into-attention implementation.

```cuda
cunn_SoftMaxForward(outscalar_t *output, const scalar_t *input, int classes)
{
  extern __shared__ unsigned char smem[];
  auto sdata = reinterpret_cast<accscalar_t*>(smem);

  // forward pointers to batch[blockIdx.x]
  // each block handles a sample in the mini-batch
  input += static_cast<int64_t>(blockIdx.x) * classes;
  output += static_cast<int64_t>(blockIdx.x) * classes;

  const int shift = ((uint64_t)input) % ALIGN_BYTES / sizeof(scalar_t);
  const int output_shift = ((uint64_t)output) % ALIGN_BYTES / sizeof(outscalar_t);

  // find the max
  accscalar_t threadMax = ilpReduce<MaxFloat, ILP, scalar_t, accscalar_t>(
    shift, input, classes, MaxFloat<scalar_t, accscalar_t>(), std::numeric_limits<accscalar_t>::lowest());
  accscalar_t max_k = blockReduceWarp<Max, accscalar_t>(sdata, threadMax,
    Max<accscalar_t>(), std::numeric_limits<accscalar_t>::lowest());

  // reduce all values
  accscalar_t threadExp = ilpReduce<SumExpFloat, ILP, scalar_t, accscalar_t>(
    shift, input, classes, SumExpFloat<scalar_t, accscalar_t>(max_k), static_cast<accscalar_t>(0));
  accscalar_t sumAll = blockReduceWarp<Add, accscalar_t>(sdata, threadExp,
    Add<accscalar_t>(), static_cast<accscalar_t>(0));
... [abridged: truncated at 24 lines of excerpt] ...
```

**Family fields:** Row softmax; block-per-sample; shared-memory reduction.

**Annotations:**

- One block per sample; shared-memory tree reduction.
- Distinct from attention online softmax (separate code path).
- Not checked: dispatch/ILP variants.

### SM-3. Triton reduce (softmax path, `triton_kernels/reduce.py`)

**Provenance:** triton @ `a75aa4e5` · `python/triton_kernels/triton_kernels/reduce.py` L349–L430 (`_reduce_forward_inner`, abridged) · license MIT · language Triton Python · backend Triton · status verified-source, abridged.

The `triton_kernels` reduce machinery implements softmax (and sum/mean/max) reductions with configurable opt flags (the `_select_reduce_forward_config` host side picks block sizes). kernels.md records the softmax path under Triton. The `_create_row_idxs` kernel (L237) supports masked row reduction.

```python
@triton.jit(noinline=True)
def _reduce_forward_inner(pid_s0, pid_s1,
                          args,
                          BLOCK_S0: tl.constexpr,
                          USE_STATIC_LOOP: tl.constexpr,
                          LIMIT: tl.constexpr):
    X = args.X
    stride_xr = args.stride_xr
    stride_x0 = args.stride_x0
    stride_x1 = args.stride_x1
    XMx = args.XMx
    stride_xmxr = args.stride_xmxr
    stride_xmx0 = args.stride_xmx0
    stride_xmx1 = args.stride_xmx1
    Y = args.Y
    stride_y0 = args.stride_y0
    stride_y1 = args.stride_y1
    YMx = args.YMx
    stride_ymx0 = args.stride_ymx0
    stride_ymx1 = args.stride_ymx1
    Mask = args.Mask
    stride_mr = args.stride_mr
    stride_m0 = args.stride_m0
    stride_m1 = args.stride_m1
... [abridged: truncated at 24 lines of excerpt] ...
```

**Family fields:** Row reduction; Triton; softmax/sum/mean; masked.

**Annotations:**

- Configurable reduction (softmax/sum/mean) via opt flags.
- Masked row reduction support.
- Not checked: full config logic.

### SM-4. llama.cpp SYCL softmax (`softmax.cpp`)

**Provenance:** llama-cpp @ `713fee7f` · `ggml/src/ggml-sycl/softmax.cpp` L1–L60 (`abridged`) · license MIT · language SYCL · backend SYCL · status verified-source, abridged.

SYCL softmax mirroring the CUDA family. Recorded for cross-backend equivalence.

```cpp
#include "softmax.hpp"
#include <cstdint>
#include <utility>
#include <cmath>


template <typename T> static __dpct_inline__ float t2f32(T val) {
    return (float) val;
}

template <> float __dpct_inline__ t2f32<sycl::half>(sycl::half val) {
  return sycl::vec<sycl::half, 1>(val)
      .convert<float, sycl::rounding_mode::automatic>()[0];
}

struct soft_max_params {

    int64_t nheads;
    uint32_t n_head_log2;
    int64_t ncols;
    int64_t nrows_x;
    int64_t nrows_y;
    int64_t ne00;
    int64_t ne01;
... [abridged: truncated at 24 lines of excerpt] ...
```

**Family fields:** As SM-1; SYCL.

**Annotations:**

- Mirror of SM-1.
- Not checked: full body.

### SM-5. llama.cpp WebGPU + Metal + Vulkan + OpenCL softmax

**Provenance:** llama-cpp @ `713fee7f` · `ggml/src/ggml-webgpu/wgsl-shaders/soft_max.wgsl` L80–L140 + `ggml/src/ggml-metal/kernels/softmax.metal` L3–L108 + `ggml/src/ggml-vulkan/vulkan-shaders/soft_max.comp` L174–L195 + `soft_max_large_common.glsl` + `ggml/src/ggml-opencl/kernels/softmax_f32.cl` L24–L75 (`abridged`) · license MIT · languages WGSL/Metal/SPIR-V/OpenCL · backends WebGPU/Metal/Vulkan/OpenCL · status verified-source, abridged.

Four backends, one algorithm: numerically stable row softmax with workgroup reduction. The Vulkan `soft_max_large_common.glsl` holds the large-row reduction; the Metal `softmax.metal` has a second kernel (L109+, likely backward or large variant). kernels.md records all four under softmax.

```wgsl
fn inter_value(i: u32) -> f32 {
    return src[i];
}
fn update(i: u32, val: f32) {
    src[i] = val;
}

#else
fn inter_value(i: u32) -> f32 {
    return dst[i];
}
fn update(i: u32, val: f32) {
    dst[i] = val;
}
#endif

#ifdef HAS_MASK
fn mask_val(i: u32) -> f32 {
    return f32(mask[i]);
}

#else
fn mask_val(i: u32) -> f32 {
    return 0.0;
... [abridged: truncated at 24 lines of excerpt] ...
```

**Family fields:** As SM-1; four backends.

**Annotations:**

- Workgroup reduction in all four; max+exp+sum+normalize.
- Vulkan large-row common include.
- Not checked: full bodies.


## Embedding / gather + scatter

Canonical row: [`kernels.md` § get_rows / embedding](kernels.md). Token embeddings, `get_rows`/`set_rows`/`getrows`/`set-rows`, gather/scatter, KV insertion + cache scatter. Source-present across CUDA, SYCL, Vulkan, OpenCL, Metal, WebGPU, Triton (xformers `k_index_select_cat`), and CPU.

### EMB-1. llama.cpp CUDA `get_rows` (embedding gather)

**Provenance:** llama-cpp @ `713fee7f` · `ggml/src/ggml-cuda/getrows.cu` L6–L43 (`k_get_rows`, abridged) + L44 (`k_get_rows_kq`) + L73/L105 (float/vec variants) · license MIT · language CUDA C++ · backend CUDA · status verified-source, abridged.

Embedding gather: for each output row, copy the source row indexed by the token id. Four variants (quantized, kq, float, float-vec) handle different src/dst types. The same primitive serves token embeddings and KV-cache row gathering (§PAGED-4). The SYCL/OpenCL/WebGPU/Vulkan twins are inventory-equivalent.

```cuda
static __global__ void k_get_rows(
        const void * __restrict__ src0, const int32_t * __restrict__ src1, dst_t * __restrict__ dst,
        const int64_t ne00, /*const int64_t ne01, const int64_t ne02, const int64_t ne03,*/
        /*const int64_t ne10,*/ const int64_t ne11, const uint3 ne12_fdv, /*const int64_t ne13,*/
        /*const size_t s0,*/ const size_t s1, const size_t s2, const size_t s3,
        /*const size_t nb00,*/ const size_t nb01, const size_t nb02, const size_t nb03,
        const size_t s10, const size_t s11, const size_t s12/*, const size_t s13*/) {

    ggml_cuda_pdl_sync();
    for (int64_t z = blockIdx.z; z < ne11*(int64_t)ne12_fdv.z; z += gridDim.z) {
        for (int64_t i00 = 2*(blockIdx.y*blockDim.x + threadIdx.x); i00 < ne00; i00 += gridDim.y*blockDim.x) {
            // The x and y dimensions of the grid are swapped because the maximum allowed grid size for x is higher.
            const int i10 =  blockIdx.x;
            const uint2 dm  = fast_div_modulo((uint32_t)z, ne12_fdv);
            const int i11 =  dm.x;
            const int i12 =  dm.y;

            const int i01 = src1[i10*s10 + i11*s11 + i12*s12];

            dst_t * dst_row = dst + i10*s1 + i11*s2 + i12*s3;
            const void * src0_row = (const char *) src0 + i01*nb01 + i11*nb02 + i12*nb03;

            const int ib   =  i00/qk;      // block index
            const int iqs  = (i00%qk)/qr;  // quant index
... [abridged: truncated at 24 lines of excerpt] ...
```

**Family fields:** Gather: row copy by index; types: quantized/float; dispatch: variant per type.

**Annotations:**

- Row gather by index; type-specialized variants.
- Serves both embedding lookup and KV gather.
- Not checked: other variants.

### EMB-2. llama.cpp CUDA `set_rows` (scatter / KV insertion)

**Provenance:** llama-cpp @ `713fee7f` · `ggml/src/ggml-cuda/set-rows.cu` L8–L70 (`k_set_rows_quant`, abridged) + L124 (`k_set_rows`) · license MIT · language CUDA C++ · backend CUDA · status verified-source, abridged.

Scatter: write source rows into destination rows by index (the inverse of gather). `k_set_rows_quant` handles quantized destination (KV-cache insertion into a quantized cache). The WebGPU `set_rows.wgsl`/`set_rows_quant.wgsl`, OpenCL `set_rows.cl`, and Vulkan equivalents complete the family.

```cuda
static __global__ void k_set_rows_quant(const src_t * __restrict__ src0,
                                        const idx_t * __restrict__ src1,
                                        block_type * __restrict__ dst,
                                        const int64_t ne_total,
                                        const int64_t ne10,
                                        const int64_t ne11,
                                        const int64_t ne12,
                                        const int64_t ne13,
                                        const int64_t s01,
                                        const int64_t s02,
                                        const int64_t s03,
                                        const int64_t s10,
                                        const int64_t s11,
                                        const int64_t s12,
                                        const int64_t s1,
                                        const int64_t s2,
                                        const int64_t s3,
                                        const uint3   ne00,
                                        const uint3   ne01,
                                        const uint3   ne02,
                                        const uint3   ne11_fd,
                                        const uint3   ne12_fd) {
    const int64_t i = int64_t(blockDim.x) * blockIdx.x + threadIdx.x;

... [abridged: truncated at 24 lines of excerpt] ...
```

**Family fields:** Scatter: row write by index; quantized destination variant.

**Annotations:**

- Scatter by index; quantized-destination variant for KV cache.
- Not checked: other backends' bodies.

### EMB-3. llama.cpp CUDA timestep embedding (`tsembd.cu`)

**Provenance:** llama-cpp @ `713fee7f` · `ggml/src/ggml-cuda/tsembd.cu` L3–L47 (`timestep_embedding_f32`, full file) · license MIT · language CUDA C++ · backend CUDA · status verified-source.

The diffusion timestep embedding (sinusoidal positional embedding for diffusion models): `dst[row, :] = sin/cos(timesteps[row] * freq)` with `max_period` controlling the frequency base. The README long-tail name `tsembd` maps to this kernel. The WebGPU `timestep_embedding.wgsl` is the twin.

```cuda
static __global__ void timestep_embedding_f32(const float * timesteps, float * dst, const int nb1, const int dim, const int max_period) {
    // blockIDx.y: idx of timesteps->ne[0]
    // blockIDx.x: idx of ((dim + 1) / 2) / BLOCK_SIZE
    int i = blockIdx.y;
    int j = threadIdx.x + blockIdx.x * blockDim.x;
    float * embed_data = (float *)((char *)dst +  i*nb1);

    int half = dim / 2;
    if (dim % 2 != 0 && j == half) {
        embed_data[2 * half] = 0.f;
    }

    if (j >= half) {
        return;
    }

    float timestep = timesteps[i];
    float freq = (float)expf(-logf(max_period) * j / half);
    float arg = timestep * freq;
    embed_data[j] = cosf(arg);
    embed_data[j + half] = sinf(arg);
}

static void timestep_embedding_f32_cuda(const float * x, float * dst, const int ne00, const int nb1,
... [abridged: truncated at 24 lines of excerpt] ...
```

**Family fields:** Embedding: sinusoidal timestep; diffusion; elementwise sin/cos.

**Annotations:**

- Sinusoidal embedding: sin/cos of timestep × inverse frequencies.
- Full file is short (47 lines); complete kernel shown.
- Not checked: WebGPU twin.

### EMB-4. xFormers Triton index_select_cat (`k_index_select_cat.py`)

**Provenance:** xformers @ `bad12945` · `xformers/ops/_triton/k_index_select_cat.py` L11–L60 (fwd kernel, abridged) + L82–L126 (bwd) · license BSD-style · language Triton Python · backend Triton · status verified-source, abridged.

The README long-tail name `k_index_select_cat` is a real Triton kernel here: forward + backward index-select-concat (gather rows by index, concatenate). Used in attention/embedding paths. Recorded because the README lists this exact name.

```python
@triton.jit
def index_select_cat_fwd_kernel(
    output_ptr,  # *Pointer* to output tensor.
    source_ptr,  # *Pointer* to source tensor.
    index_ptr,  # *Pointer* to index tensor.
    num_indices,
    num_cols,
    stride0,  # Stride information of source tensor.
    stride1,
    BLOCK_SIZE_INDEX: tl.constexpr,  # Number of indices each program should process.
    BLOCK_SIZE_COL: tl.constexpr,  # Number of cols each program should process.
):
    pid0 = tl.program_id(axis=0)  # We use 2D launch grid
    pid1 = tl.program_id(axis=1)

    indices = pid0 * BLOCK_SIZE_INDEX + tl.arange(0, BLOCK_SIZE_INDEX)
    rows = tl.load(index_ptr + indices, mask=(indices < num_indices))
    cols = pid1 * BLOCK_SIZE_COL + tl.arange(0, BLOCK_SIZE_COL)

    source_offsets = source_ptr + rows[:, None] * stride0 + cols[None, :] * stride1
    mask = (indices[:, None] < num_indices) & (cols[None, :] < num_cols)
    output = tl.load(source_offsets, mask=mask)

    output_offsets = output_ptr + indices[:, None] * stride0 + cols[None, :] * stride1
... [abridged: truncated at 24 lines of excerpt] ...
```

**Family fields:** Gather+concat: index select; Triton; fwd+bwd.

**Annotations:**

- Fwd + bwd index-select-concat in Triton.
- README long-tail name verified as real symbol.
- Not checked: full body.

### EMB-5. llama.cpp WebGPU / Vulkan / OpenCL gather+scatter

**Provenance:** llama-cpp @ `713fee7f` · `ggml/src/ggml-webgpu/wgsl-shaders/get_rows.wgsl` L7–L60 + `set_rows.wgsl` + `set_rows_quant.wgsl` + `ggml/src/ggml-vulkan/vulkan-shaders/get_rows.comp` L8–L45 + `get_rows_back.comp` + `get_rows_quant.comp` + `ggml/src/ggml-opencl/kernels/get_rows.cl` L62–L100 + `set_rows.cl` L14–L55 (`abridged`) · license MIT · languages WGSL/SPIR-V/OpenCL · backends WebGPU/Vulkan/OpenCL · status verified-source, abridged.

Three backends carry the gather/scatter family. The Vulkan `get_rows_back.comp` (README long-tail `get_rows_back`) is the backward/scatter variant. kernels.md records these under get_rows/embedding.

```wgsl
fn copy_elements(src_base: u32, dst_base: u32, offset: u32) {
    dst[(dst_base / 4) + offset] = src[(src_base / 4) + offset];
}
#endif

#ifdef F32
fn copy_elements(src_base: u32, dst_base: u32, offset: u32) {
    dst[dst_base + offset] = src[src_base + offset];
}
#endif

#ifdef F16
fn copy_elements(src_base: u32, dst_base: u32, offset: u32) {
    dst[dst_base + offset] = f32(src[src_base + offset]);
}
#endif

#ifdef I32
fn copy_elements(src_base: u32, dst_base: u32, offset: u32) {
    dst[dst_base + offset] = src[src_base + offset];
}
#endif

#ifdef BF16
... [abridged: truncated at 24 lines of excerpt] ...
```

**Family fields:** Gather/scatter; three backends; quantized variants.

**Annotations:**

- `copy_elements` overloads handle type/shape variants.
- Vulkan `get_rows_back` = backward/scatter.
- Not checked: full bodies.


## Top-k / argsort + sampling

Canonical row: [`kernels.md` § Argmax / argsort / top-k](kernels.md). `argmax`, `argsort`, `topk`, `top-k`, `top-k-mask`, `grouped_topk`, `topk-moe`, `topk_radix`, top-k+top-p, temperature+softmax sampling, repetition penalties. Source-present across CUDA, SYCL, Vulkan, OpenCL, WebGPU, Triton, and the SGLang JIT top-k.

### TOPK-1. llama.cpp CUDA radix top-k (`top-k.cu`)

**Provenance:** llama-cpp @ `713fee7f` · `ggml/src/ggml-cuda/top-k.cu` L143–L175 (`top_k_radix_select`, abridged) + L99 (`top_k_radix_init`) + L107 (`top_k_radix_histogram`) + L175 (`top_k_radix_gather`) · license MIT · language CUDA C++ · backend CUDA · status verified-source, abridged.

Radix top-k: histogram over bit-ranges, then select the k-th value, then gather. Four kernels (init/histogram/select/gather) implement the radix selection. The README long-tail names `top-k`, `top-k-mask`, `topk_radix` map here; the Vulkan `topk_radix_select.comp` and `topk_nary_search.comp` are twins, and `top-k-mask.cu` is the masked variant.

```cuda
static __global__ void top_k_radix_select(
        const int * __restrict__ block_histograms,
        top_k_radix_state * __restrict__ states,
        int blocks_per_row,
        int shift) {
    constexpr int NBINS = 1 << RADIX_BITS;

    const int row = blockIdx.x;
    const int tid = threadIdx.x;
    __shared__ int histogram[NBINS];

    int count = 0;
    for (int row_block = 0; row_block < blocks_per_row; ++row_block) {
        const size_t offset = ((size_t) row * blocks_per_row + row_block) * NBINS;
        count += block_histograms[offset + tid];
    }
    histogram[tid] = count;
    __syncthreads();

    if (tid == 0) {
        top_k_radix_state state = states[row];
        int bin = NBINS - 1;
        while (bin > 0 && histogram[bin] < state.rank) {
            state.rank -= histogram[bin--];
... [abridged: truncated at 24 lines of excerpt] ...
```

**Family fields:** Top-k: radix selection; histogram+select+gather.

**Annotations:**

- Radix selection: histogram → select → gather.
- Four-kernel pipeline.
- Not checked: mask variant, Vulkan twins.

### TOPK-2. llama.cpp CUDA argsort (`argsort.cu`)

**Provenance:** llama-cpp @ `713fee7f` · `ggml/src/ggml-cuda/argsort.cu` L202–L260 (`k_argsort_f32_i32`, abridged) + L13/L23 (init kernels) · license MIT · language CUDA C++ · backend CUDA · status verified-source, abridged.

Bitonic/radix argsort for sampling (sort logits to sample). The OpenCL `argsort.cl` and Vulkan `argsort.comp`/`argsort_large.comp`/`topk_argsort.comp` are twins. The README long-tail `argsort` maps here.

```cuda
static __global__ void k_argsort_f32_i32(const float * x, int * dst, const int ncols, int ncols_pad) {
    const int row = blockIdx.x;

    const float * x_row = x + row * ncols;
    extern __shared__ int dst_row[];

    // initialize indices
    for (int col = threadIdx.x; col < ncols_pad; col += blockDim.x) {
        dst_row[col] = col;
    }

    __syncthreads();

    for (int k = 2; k <= ncols_pad; k *= 2) {
        for (int j = k / 2; j > 0; j /= 2) {
            for (int col = threadIdx.x; col < ncols_pad; col += blockDim.x) {
                bitonic_step<order>(x_row, dst_row, ncols, col, k, j);
            }
            __syncthreads();
        }
    }

    // copy the result to dst without the padding
    for (int col = threadIdx.x; col < ncols; col += blockDim.x) {
... [abridged: truncated at 24 lines of excerpt] ...
```

**Family fields:** Argsort: sort indices; sampling support.

**Annotations:**

- Argsort for sampling.
- Not checked: algorithm (bitonic vs radix).

### TOPK-3. SGLang JIT fast top-k (`fast_topk.cuh`)

**Provenance:** sglang @ `be59d565` · `python/sglang/kernels/jit/csrc/elementwise/fast_topk.cuh` L214–L250 (`fast_topk_kernel`, abridged) · license Apache-2.0 · language CUDA C++ (JIT-compiled) · backend CUDA/ROCm · status verified-source, abridged.

A JIT-compiled per-row top-k over ragged rows (`fast_topk_kernel<kTopK, kUsePDL>`): naive path for short rows, radix-select for long rows, with PDL (programmatic dependent launch) support (`device::PDLWaitPrimary/TriggerSecondary`). The Python wrapper (`fast_topk.py` L21 `_jit_fast_topk_module`) compiles per-topk-value. This is source fusion of selection + PDL launch optimization.

```cuda
def _jit_fast_topk_module(topk: int) -> Module:
    """Compile and cache the JIT fast top-k module for a given k."""
    # Checks on the compile key live here, not in `fast_topk`: `cache_once`
    # keys on `topk`, so this runs once per specialisation.
    if topk not in _FAST_TOPK_SUPPORTED_K:
        raise RuntimeError(
            f"Unsupported topk {topk}. Supported: {_FAST_TOPK_SUPPORTED_K}"
        )
    args = make_cpp_args(topk, is_arch_support_pdl())
    return load_jit(
        "fast_topk",
        *args,
        cuda_files=["elementwise/fast_topk.cuh"],
        cuda_wrappers=[("fast_topk", f"FastTopKKernel<{args}>::run")],
    )


def fast_topk(
    score: torch.Tensor,
    lengths: torch.Tensor,
    topk: int,
    row_starts: Optional[torch.Tensor] = None,
) -> torch.Tensor:
    """
... [abridged: truncated at 24 lines of excerpt] ...
```

**Family fields:** Top-k: ragged rows; naive/radix paths; PDL launch.

**Annotations:**

- Naive vs radix-select path by row length.
- PDL (programmatic dependent launch) hooks in source.
- JIT-compiled per topk value.
- Not checked: radix_select_topk body.

### TOPK-4. Triton grouped top-k (`triton_kernels/topk.py`)

**Provenance:** triton @ `a75aa4e5` · `python/triton_kernels/triton_kernels/topk_details/_topk_forward.py` L15–L90 (`fpval_to_key`, `get_topmask_and_fullmask`, abridged) · license MIT · language Triton Python · backend Triton · status verified-source, abridged.

The `triton_kernels` top-k for MoE routing (grouped top-k): converts FP values to sortable keys (`fpval_to_key`), computes top-masks. The README long-tail names `grouped_topk`, `topk-moe` map to this family (the CUDA `topk-moe.cu` is §MOE-2). The `topk_backward.py` sibling provides gradients.

```python
@triton.jit
def fpval_to_key(x):
    tm, fm = get_topmask_and_fullmask(x)
    return x ^ tl.where((x & tm) != 0, fm, tm)


@triton.jit
def key_to_fpval(x):
    tm, fm = get_topmask_and_fullmask(x)
    return x ^ tl.where((x & tm) == 0, fm, tm)


# stable top-k tie-breaks to value with smaller index
@triton.jit
def indx_to_key(indx, N_EXPTS_PAD: tl.constexpr):
    return N_EXPTS_PAD - indx


@triton.jit
def key_to_indx(indx, N_EXPTS_PAD: tl.constexpr):
    return N_EXPTS_PAD - indx


@triton.jit
... [abridged: truncated at 24 lines of excerpt] ...
```

**Family fields:** Grouped top-k: MoE routing; Triton; fwd+bwd.

**Annotations:**

- FP→sortable-key conversion for exact top-k.
- Top-mask computation.
- Not checked: full body.

### TOPK-5. llama.cpp WebGPU argmax + argsort

**Provenance:** llama-cpp @ `713fee7f` · `ggml/src/ggml-webgpu/wgsl-shaders/argmax.wgsl` L32–L90 + `argsort.wgsl` + `argsort_merge.wgsl` (abridged) · license MIT · language WGSL · backend WebGPU · status verified-source, abridged.

WebGPU argmax/argsort for sampling. The OpenCL `argmax.cl`/`argsort.cl` and Vulkan `argmax.comp`/`topk_argsort.comp`/`topk_moe.comp` complete the cross-backend set. kernels.md records these under Argmax/argsort/top-k.

```wgsl
fn main(@builtin(workgroup_id) wid: vec3<u32>,
        @builtin(local_invocation_id) lid: vec3<u32>) {
    let row_idx = params.offset_src + wid.x * params.ne0;
    var local_pair = Pair(FLOAT_MIN, -1);
#ifdef VEC4
    for (var col = lid.x; col < params.ne0/VEC_SIZE; col += WG_SIZE) {
        let vec_val = src[row_idx / VEC_SIZE + col];
        for (var v = 0u; v < VEC_SIZE; v++) {
            let val = vec_val[v];
            if (val >= local_pair.value) {
                local_pair = Pair(val, i32(col * VEC_SIZE + v));
            }
        }
    }
#else
    for (var col = lid.x; col < params.ne0; col += WG_SIZE) {
        if (src[row_idx + col] >= local_pair.value) {
            local_pair = Pair(src[row_idx + col], i32(col));
        }
    }
#endif
    shared_max[lid.x] = local_pair;
    workgroupBarrier();
    var offset: u32 = WG_SIZE >> 1;
... [abridged: truncated at 24 lines of excerpt] ...
```

**Family fields:** Argmax/argsort: sampling; WebGPU/OpenCL/Vulkan.

**Annotations:**

- Argmax + argsort (+ merge variant).
- Not checked: full bodies.

### TOPK-6. vLLM MoE top-k + softmax routing — see MOE-4/MOE-10

**Provenance:** vllm @ `81132543` · `csrc/moe/grouped_topk_kernels.cu` (MOE-4) + `topk_softmax_kernels.cu` (MOE-10) · status verified-source.

Cross-reference: the vLLM MoE routing top-k kernels are excerpted as MOE-4 and MOE-10. The `topk_softplus_sqrt_*` family (10+ dtype files) are instantiation variants recorded in kernels.md.

*No code block — see notes.*

**Family fields:** See MOE-4/MOE-10.

**Annotations:**

- See MOE-4, MOE-10.


## Linear attention / GDN / SSM / WKV / GLA

Canonical row: [`kernels.md` § Linear attention (GDN / SSM / WKV / GLA)](kernels.md). Recurrent + chunked scan; gated delta net (GDN), state-space models (Mamba/SSM), WKV, GLA. Source-present across CUDA, SYCL, Metal, WebGPU, Vulkan, OpenCL, Triton (sglang FLA), and the vLLM ROCm KDA kernel. This is one of the broadest families in the clones.

### LIN-1. llama.cpp CUDA gated delta net (`gated_delta_net.cu` + `gated-delta-net-mma.cu`)

**Provenance:** llama-cpp @ `713fee7f` · `ggml/src/ggml-cuda/gated_delta_net.cu` L28–L110 (`gated_delta_net_cuda`, abridged) + `gated-delta-net-mma.cu` L149–L235 (`gdn_single`, abridged) · license MIT · language CUDA C++ · backend CUDA · status verified-source, abridged.

The GDN (gated delta net) recurrent update: `gated_delta_net_cuda` is the scalar path (launch bounds keyed to warp size and S_v), `gdn_single` is the MMA (tensor-core) path for the delta-rule state update. The README long-tail names `gated_delta_net`, `gated-delta-net-mma` map here. The SYCL twin (`gated_delta_net.cpp`), Metal (`gated_delta_net.metal`), WebGPU (`gated_delta_net.wgsl`), Vulkan (`gated_delta_net.comp`), OpenCL (`gated_delta_net.cl`) implement the same recurrence; the SGLang Triton FLA family (§LIN-8) is the chunked/portable variant.

```cuda
__global__ void __launch_bounds__((ggml_cuda_get_physical_warp_size() < S_v ? ggml_cuda_get_physical_warp_size() : S_v) * 4, 2)
gated_delta_net_cuda(const float * q,
                                     const float * k,
                                     const float * v,
                                     const float * g,
                                     const float * beta,
                                     const float * curr_state,
                                     float *       dst,
                                     float *       state,
                                     int64_t       H,
                                     int64_t       n_tokens,
                                     int64_t       n_seqs,
                                     int64_t       sq1,
                                     int64_t       sq2,
                                     int64_t       sq3,
                                     int64_t       sv1,
                                     int64_t       sv2,
                                     int64_t       sv3,
                                     int64_t       sb1,
                                     int64_t       sb2,
                                     int64_t       sb3,
                                     const uint3   neqk1_magic,
                                     const uint3   rq3_magic,
                                     float         scale,
... [abridged: truncated at 24 lines of excerpt] ...
```

**Family fields:** GDN: recurrent state update; delta rule; scalar+MMA paths; state cache.

**Annotations:**

- Scalar path (`gated_delta_net_cuda`) + MMA path (`gdn_single`) = two implementations.
- Recurrent state (`curr_state`) updated per token; delta rule.
- Not checked: MMA path details, other backends.

### LIN-2. llama.cpp CUDA WKV (`wkv.cu`) + GLA (`gla.cu`)

**Provenance:** llama-cpp @ `713fee7f` · `ggml/src/ggml-cuda/wkv.cu` L69–L142 (`rwkv_wkv7_f32`, abridged) + L5 (`rwkv_wkv_f32`) + L143 (wkv7 variant) + `gla.cu` L5–L93 (`gated_linear_attn_f32`, full) · license MIT · language CUDA C++ · backend CUDA · status verified-source, abridged.

WKV (RWKV) linear attention: `rwkv_wkv_f32` (WKV6) and `rwkv_wkv7_f32` (WKV7) implement the recurrent WKV scan over (B, T, C, H). GLA (gated linear attention) is `gated_linear_attn_f32` (the full 93-line file is shown). The README long-tail names `wkv`, `gla` map here. The SYCL twins (`wkv.cpp`, `gla.cpp`), Metal (`wkv.metal`), Vulkan (`wkv6/wkv7.comp`, `gla.comp`), OpenCL (`gated_delta_net.cl` covers GDN; WKV/GLA via respective files) complete the set.

```cuda
static __global__ void rwkv_wkv7_f32(const int B, const int T, const int C, const int H, const float * r, const float * w, const float * k, const float * v, const float * a, const float * b, const float * s, float * dst) {
    const int tid = threadIdx.x;
    const int bid = blockIdx.x;

    const int head_size = block_size;
    const int batch_i = bid / H;
    const int head_i = bid % H;
    const int state_size = C * head_size;
    const int n_seq_tokens = T / B;

    float state[head_size];
    __shared__ float _r[head_size], _w[head_size], _k[head_size], _a[head_size], _b[head_size];

    #pragma unroll
    for (int i = 0; i < head_size; i++) {
        state[i] = s[batch_i * state_size + head_i * head_size * head_size + tid * head_size + i];
    }

    for (int t = batch_i * n_seq_tokens * C + head_i * head_size + tid; t < (batch_i + 1) * n_seq_tokens * C + head_i * head_size + tid; t += C) {
        __syncthreads();
        _r[tid] = r[t];
        _w[tid] = w[t];
        _k[tid] = k[t];
        _a[tid] = a[t];
... [abridged: truncated at 24 lines of excerpt] ...
```

**Family fields:** WKV/GLA: recurrent scan; state cache; (B,T,C,H) layout.

**Annotations:**

- WKV6 + WKV7 variants; recurrent scan over T.
- GLA full file shown (93 lines).
- Not checked: other backends.

### LIN-3. llama.cpp CUDA SSM scan + conv (`ssm-scan.cu` + `ssm-conv.cu`)

**Provenance:** llama-cpp @ `713fee7f` · `ggml/src/ggml-cuda/ssm-scan.cu` L34–L143 (`__launch_bounds__(splitD,1)` kernel, abridged) + L144 (d_state kernel) + L388 (`ssm_ssd_prepare_dt_kernel`) + L474 (`ssm_ssd_pre_matmul_kernel`) + `ssm-conv.cu` L6–L60 (`ssm_conv_f32`, abridged) · license MIT · language CUDA C++ · backend CUDA · status verified-source, abridged.

The Mamba/SSM family: `ssm-scan.cu` holds the SSD (state-space duality) scan kernels (prepare_dt, pre_matmul, scan), `ssm-conv.cu` holds the causal conv1d stage (`ssm_conv_f32`, `ssm_conv_long_token_f32`). The README long-tail names `ssm-conv`, `ssm-scan`, `ssm_conv`, `ssm_scan` map here. The WebGPU `ssm_scan.wgsl`/`ssm_conv.wgsl`, Metal `ssm.metal`, OpenCL `ssm_scan.cl`/`ssm_conv.cl`, Vulkan `ssm_scan.comp`/`ssm_conv.comp`, SYCL `ssm_scan.cpp`/`ssm_conv.cpp` complete the set; the ThunderKittens `mamba2.cu` (§LIN-7) is the tile-DSL variant.

```cuda
__global__ void __launch_bounds__(splitD, 1)
    ssm_scan_f32(const float * src0_ptr, const float * src1_ptr, const float * src2_ptr,
                 const float * src3_ptr, const float * src4_ptr, const float * src5_ptr,
                 const int32_t * src6_ptr, float * dst_ptr,
                 const int src0_nb2, const int src0_nb3, const int src1_nb2, const int src1_nb3,
                 const int src2_nb1, const int src2_nb2, const int src3_nb1,
                 const int src4_nb2, const int src4_nb3, const int src5_nb2, const int src5_nb3,
                 const int64_t s_off, const int64_t d_inner, const int64_t L_param)
{
    const float   * GGML_CUDA_RESTRICT src0 = src0_ptr;
    const float   * GGML_CUDA_RESTRICT src1 = src1_ptr;
    const float   * GGML_CUDA_RESTRICT src2 = src2_ptr;
    const float   * GGML_CUDA_RESTRICT src3 = src3_ptr;
    const float   * GGML_CUDA_RESTRICT src4 = src4_ptr;
    const float   * GGML_CUDA_RESTRICT src5 = src5_ptr;
    const int32_t * GGML_CUDA_RESTRICT src6 = src6_ptr;
    float         * GGML_CUDA_RESTRICT dst  = dst_ptr;
    const size_t L = L_template == 0 ? L_param : L_template;
    ggml_cuda_pdl_sync();
    const float *s0_block = (const float *)((const char *)src0 + src6[blockIdx.x] * src0_nb3 + blockIdx.y * splitD * src0_nb2);
    const float *x_block = (const float *)((const char *)src1 + (blockIdx.x * src1_nb3) + blockIdx.y * splitD * sizeof(float));
    const float *dt_block = (const float *)((const char *)src2 + (blockIdx.x * src2_nb2) + blockIdx.y * splitD * sizeof(float));
    const float *A_block = (const float *)((const char *)src3 + blockIdx.y * splitD * src3_nb1);
    const float *B_block = (const float *)((const char *)src4 + (blockIdx.x * src4_nb3));
... [abridged: truncated at 24 lines of excerpt] ...
```

**Family fields:** SSM/Mamba: scan + conv stages; recurrent state; chunked (SSD).

**Annotations:**

- SSD scan: prepare_dt → pre_matmul → scan (multi-kernel pipeline).
- Causal conv1d stage separate (`ssm_conv_f32`).
- Not checked: other backends, mamba2 TK variant.

### LIN-4. llama.cpp SYCL GDN / WKV / GLA / SSM

**Provenance:** llama-cpp @ `713fee7f` · `ggml/src/ggml-sycl/gated_delta_net.cpp` L1–L80 + `wkv.cpp` L1–L70 + `gla.cpp` L1–L107 + `ssm_scan.cpp` L1–L90 + `ssm_conv.cpp` (abridged) · license MIT · language SYCL · backend SYCL · status verified-source, abridged.

The SYCL backend carries the full linear-attention family (GDN, WKV, GLA, SSM scan/conv) mirroring the CUDA set. Recorded for cross-backend equivalence; bodies not individually excerpted to control size.

```cpp
#include <sycl/sycl.hpp>
#include "dpct/helper.hpp"
#include "common.hpp"
#include "ggml.h"
#include "gated_delta_net.hpp"
#include <cmath>

#ifdef GGML_SYCL_DMMV_HAS_ESIMD
#    include <sycl/ext/intel/esimd.hpp>

static void launch_gated_delta_net_esimd(const float *   q,
                                         const float *   k,
                                         const float *   v,
                                         const float *   g,
                                         const float *   beta,
                                         const float *   curr_state,
                                         float *         dst,
                                         float *         state,
                                         int64_t         H,
                                         int64_t         n_tokens,
                                         int64_t         n_seqs,
                                         int64_t         sq1,
                                         int64_t         sq2,
                                         int64_t         sq3,
... [abridged: truncated at 24 lines of excerpt] ...
```

**Family fields:** As LIN-1/2/3; SYCL.

**Annotations:**

- Full family present in SYCL (GDN/WKV/GLA/SSM).
- Not checked: individual bodies.

### LIN-5. llama.cpp Metal + WebGPU + Vulkan + OpenCL linear attention

**Provenance:** llama-cpp @ `713fee7f` · `ggml/src/ggml-metal/kernels/gated_delta_net.metal` L9–L100 + `wkv.metal` L88–L160 + `ssm.metal` L7–L72 + `ggml/src/ggml-webgpu/wgsl-shaders/gated_delta_net.wgsl` L102–L160 + `ssm_scan.wgsl` L78–L140 + `ssm_conv.wgsl` + `ggml/src/ggml-vulkan/vulkan-shaders/gated_delta_net.comp` L116–L160 + `gla.comp` L25–L70 + `wkv7.comp` L26–L70 + `ssm_scan.comp` L53–L95 + `ssm_conv.comp` L26–L70 + `ggml/src/ggml-opencl/kernels/gated_delta_net.cl` L85–L130 + `ssm_scan.cl` L29–L75 + `dsv4_hc.cl` L12–L55 (`abridged`) · license MIT · languages Metal/WGSL/SPIR-V/OpenCL · backends Metal/WebGPU/Vulkan/OpenCL · status verified-source, abridged.

Four more backends carry GDN/WKV/SSM/GLA. The WebGPU `gated_delta_net.wgsl` (`main` at L102) and `ssm_scan.wgsl` (state-slot indexing) are excerpted below; the rest are inventory-equivalent. kernels.md records all of these under the linear-attention row.

```wgsl
fn main(
    @builtin(workgroup_id) workgroup_id: vec3<u32>,
    @builtin(local_invocation_id) local_id: vec3<u32>
) {
    let head_id = workgroup_id.x;
    let seq_id = workgroup_id.y;
    let col = local_id.x;

    let iq1 = head_id % params.neq1;
    let iq3 = seq_id / params.rq3;

    let state_size = S_V * S_V;
    // input state holds s0 only [S_v, S_v, H, n_seqs]: per-seq stride is H*D.
    let state_in_base = (seq_id * params.h + head_id) * state_size;
    let state_out_base = (seq_id * params.h + head_id) * state_size;

#ifdef FUSED_CACHE
    let state_size_per_snap = params.dst_fuse_nb2;
    let snap_off = params.dst_fuse_off;
#else
    let state_size_per_snap = state_size * params.h * params.n_seqs;
    let snap_off = params.s_off;
#endif

... [abridged: truncated at 24 lines of excerpt] ...
```

**Family fields:** As LIN-1/2/3; four backends.

**Annotations:**

- WebGPU GDN `main` (L102) + ssm_scan state-slot indexing.
- Metal gated_delta_net/wkv/ssm kernels.
- Vulkan GDN/GLA/WKV7/SSM shaders.
- OpenCL GDN/SSM/dsv4_hc.
- Not checked: full bodies.

### LIN-6. MLX Metal gated delta update (`gated_delta_update.metal`)

**Provenance:** mlx @ `85e9a4ea` · `mlx/backend/metal/kernels/gated_delta_update.metal` L1–L50 (`abridged`) · license MIT · language Metal · backend Metal (Apple) · status verified-source, abridged.

MLX ships a gated-delta-update Metal kernel (with `_nax` and `_vjp` variants for new-architecture and vector-Jacobian paths). Recorded for the Metal GDN row; the `_vjp` variants indicate autograd support.

```cpp
#include "mlx/backend/metal/kernels/gated_delta_update.h"
#include "mlx/backend/metal/kernels/utils.h"

using namespace metal;

#define instantiate_gated_delta_update_seq(in_type, dk, dv, hk, hv, ckpt) \
  instantiate_kernel(                                                    \
      "seq_gated_delta_" #in_type "_" #dk "_" #dv "_" #hk "_" #hv         \
      "_" #ckpt,                                                         \
      gated_delta_seq,                                                   \
      in_type,                                                           \
      dk,                                                                \
      dv,                                                                \
      hk,                                                                \
      hv,                                                                \
      ckpt)

#define instantiate_gated_delta_update_fused_chunk(in_type, dk, dv, hk, hv, c) \
  instantiate_kernel(                                                          \
      "gated_delta_fused_chunk_" #in_type "_" #dk "_" #dv "_" #hk "_" #hv      \
      "_" #c,                                                                  \
      gated_delta_fused_chunk,                                                 \
      in_type,                                                                 \
      dk,                                                                      \
... [abridged: truncated at 24 lines of excerpt] ...
```

**Family fields:** GDN: recurrent update; Metal; autograd variants.

**Annotations:**

- GDN update + nax/vjp variants.
- Not checked: full body.

### LIN-7. ThunderKittens linear attention + Mamba2 (tile DSL)

**Provenance:** thunderkittens @ `67845f5f` · `kernels/linear_attention/linear_attention.cu` L39–L110 (`abridged`) + `kernels/mamba2/mamba2.cu` L1–L60 (`abridged`) + `kernels/rotary/rotary.cu` L11–L80 (§ROPE) · license MIT · language CUDA C++ (TK tile DSL) · backend CUDA · status verified-source, abridged.

ThunderKittens expresses linear attention and Mamba2 with its tile abstraction (`__global__ __launch_bounds__(NUM_THREADS,1)` at linear_attention.cu L133; `mamba2_fwd_template` struct at mamba2.cu L50). The TK `rotary.cu` (ROPE-TK below) and GEMM kernels complete the TK family. Recorded for the CUDA tile-DSL linear-attention row.

```cuda
template<ducks::rt::row_layout RT>
__device__ static inline void wg_mask(RT &dst, const RT &src, float slope) {
    const typename RT::dtype packed_val = base_types::packing<typename RT::dtype>::pack(0.0f);

    int i = warpid() % kittens::WARPGROUP_WARPS;
    #pragma unroll
    for(int j = 0; j < dst.width; j++) {
        if(j < i) { // below the diagonal, copy
            #pragma unroll
            for(int k = 0; k < dst.packed_per_tile; k++) {
                const int row = (i * dst.tile_size_row) + ((k % 2) * 8) + ((laneid() / 4)); 
                const int col_x = (j * dst.tile_size_col) + ((k / 2) * 8) + ((laneid() % 4) * 2);
                const int col_y = (j * dst.tile_size_col) + ((k / 2) * 8) + ((laneid() % 4) * 2) + 1;

                const float decay_x = __expf(-1.0f * slope * (row - col_x));
                const float decay_y = __expf(-1.0f * slope * (row - col_y));

                dst.tiles[i][j].data[k].x = src.tiles[i][j].data[k].x * decay_x;
                dst.tiles[i][j].data[k].y = src.tiles[i][j].data[k].y * decay_y;
            }
        }
        else if(j > i) { // above the diagonal, zero
            #pragma unroll
            for(int k = 0; k < dst.packed_per_tile; k++) {
... [abridged: truncated at 24 lines of excerpt] ...
```

**Family fields:** Linear attention/Mamba2: TK tile DSL; recurrent+chunked.

**Annotations:**

- TK tile primitives for the scan/recurrence.
- mamba2_fwd_template struct (producer/consumer setup/load/store).
- Not checked: full bodies.

### LIN-8. SGLang Triton FLA (gated delta rule, chunked + recurrent)

**Provenance:** sglang @ `be59d565` · `python/sglang/kernels/ops/attention/fla/fused_recurrent.py` L17–L126 (`fused_recurrent_gated_delta_rule_fwd_kernel`, abridged) + L188 (packed decode kernel) + `chunk_fwd.py` L40–L376 (`chunk_gated_delta_rule_fwd_kkt_solve_kernel`) + `triton_gdn_fused_proj.py` L23–L110 (§LIN-9) · license Apache-2.0 · language Triton Python · backend Triton · status verified-source, abridged.

SGLang ships a Triton FLA (flash linear attention) family: fused recurrent gated-delta-rule forward (and a packed-decode variant at L188), chunked forward (`chunk_fwd.py`, `chunk_intra.py`, `chunk_o.py`, `cumsum.py`), and fused norm/gate (`fused_norm_gate.py`). This is the portable Triton counterpart of the CUDA GDN kernels (§LIN-1): same gated delta rule, recurrent + chunked forms.

```python
def fused_recurrent_gated_delta_rule_fwd_kernel(
    q,
    k,
    v,
    g,
    beta,
    o,
    h0,
    ht,
    cu_seqlens,
    scale,
    T,
    B: tl.constexpr,
    H: tl.constexpr,
    HV: tl.constexpr,
    K: tl.constexpr,
    V: tl.constexpr,
    BK: tl.constexpr,
    BV: tl.constexpr,
    USE_INITIAL_STATE: tl.constexpr,  # whether to use initial state
    STORE_FINAL_STATE: tl.constexpr,  # whether to store final state
    IS_BETA_HEADWISE: tl.constexpr,  # whether beta is headwise vector or scalar,
    USE_QK_L2NORM_IN_KERNEL: tl.constexpr,
    IS_VARLEN: tl.constexpr,
... [abridged: truncated at 24 lines of excerpt] ...
```

**Family fields:** GDN: recurrent+chunked; Triton; FLA family.

**Annotations:**

- Fused recurrent GDN forward + packed-decode variant.
- Chunked forward family (chunk_fwd/chunk_intra/chunk_o).
- Not checked: full bodies.

### LIN-9. SGLang Triton fused GDN projection (`triton_gdn_fused_proj.py`)

**Provenance:** sglang @ `be59d565` · `python/sglang/kernels/ops/attention/triton_gdn_fused_proj.py` L23–L110 (`fused_qkvzba_split_reshape_cat_kernel`, abridged) + L169 (contiguous variant) · license Apache-2.0 · language Triton Python · backend Triton · status verified-source, abridged.

A fused GDN input-projection kernel: splits/reshapes/concats the QKVZBA projection in one Triton kernel (the "fusion" is source-present: split+reshape+cat in one kernel). Two variants (standard + contiguous). Recorded for the Triton GDN fusion row.

```python
def fused_qkvzba_split_reshape_cat_kernel(
    mixed_qkv,
    z,
    b,
    a,
    mixed_qkvz,
    mixed_ba,
    NUM_HEADS_QK: tl.constexpr,
    NUM_HEADS_V: tl.constexpr,
    HEAD_QK: tl.constexpr,
    HEAD_V: tl.constexpr,
):
    i_bs, i_qk = tl.program_id(0), tl.program_id(1)
    QKVZ_DIM_T: tl.constexpr = HEAD_QK * 2 + NUM_HEADS_V // NUM_HEADS_QK * HEAD_V * 2
    BA_DIM_T: tl.constexpr = NUM_HEADS_V // NUM_HEADS_QK * 2
    QKV_DIM_T: tl.constexpr = HEAD_QK * 2 + NUM_HEADS_V // NUM_HEADS_QK * HEAD_V
    q_end: tl.constexpr = HEAD_QK
    blk_q_ptr = (
        mixed_qkvz
        + i_bs * NUM_HEADS_QK * QKVZ_DIM_T
        + i_qk * QKVZ_DIM_T
        + tl.arange(0, q_end)
    )
    k_end: tl.constexpr = q_end + HEAD_QK
... [abridged: truncated at 24 lines of excerpt] ...
```

**Family fields:** GDN projection: fused split/reshape/cat; Triton.

**Annotations:**

- Fused split+reshape+cat projection.
- Two variants (standard/contiguous).
- Not checked: full bodies.

### LIN-10. vLLM ROCm KDA chunked attention (Kimi K3, ROCm)

**Provenance:** vllm @ `81132543` · `csrc/kimi_k3/fused_kda_chunk_kernel_rocm.cu` L577–L650 (`kda_chunk_fused`, abridged) + L1163 (`kda_group_scan`) + L1399 · license Apache-2.0 · language CUDA/HIP · backend ROCm/HIP · status verified-source, abridged.

A ROCm-specific fused chunked KDA (Kimi Delta Attention) kernel: the in-source comment at L582–L586 explains the workgroup/residency tradeoff ("one workgroup is resident per CU and no LDS/VGPR headroom can add a second. KS raises waves/SIMD by widening the workgroup instead") — source-present evidence of occupancy/register tuning. The `fused_kda_decode_kernel_rocm.cu` sibling is the decode path. Recorded for the ROCm linear-attention row.

```cuda
__global__ __launch_bounds__(64 * WAVES * KS,
                             KS) void kda_chunk_fused(Params p) {
#ifdef ROCM_USE_FUSED_PREFILL_KDA
  constexpr int kNV = BVW / 16;
  constexpr int kBV = BVW * WAVES;
  constexpr int kNThread = 64 * WAVES * KS;
  // The grid is <= num_cus at every launched shape, so one workgroup is
  // resident per CU and no LDS/VGPR headroom can add a second. KS raises
  // waves/SIMD by widening the workgroup instead.
  constexpr int kNKTL = kNKT / KS;
  constexpr int kNMTL = kNMT / KS;
  constexpr int kNKSL = kNKS / KS;
  using Tiles = KdaTiles<kBV, kNThread>;
  using L = LdsLayout<kNThread>;
  constexpr int kRegsA = 2 * decltype(Tiles::w)::kUnits;
  constexpr int kRegsB = decltype(Tiles::a)::kUnits +
                         decltype(Tiles::k)::kUnits +
                         decltype(Tiles::u)::kUnits;
  constexpr int kRegs = kRegsA > kRegsB ? kRegsA : kRegsB;

  constexpr int kStrU = kBV + L::kPad;
  constexpr int kOffU = L::kLdsBuf;
  constexpr int kOffD = kOffU + kBT * kStrU;
  constexpr int kBufE = kOffD + 2 * kK;  // decay row, fp32 in bf16 slots
... [abridged: truncated at 24 lines of excerpt] ...
```

**Family fields:** KDA: chunked+scan+decode; ROCm; occupancy-tuned.

**Annotations:**

- In-source comment documents workgroup/occupancy tradeoff (LDS/VGPR headroom).
- Chunked + group-scan + decode variants.
- Not checked: full bodies.

### LIN-11. llama.cpp CUDA DSV4 hyper-connections (`dsv4-hc.cu`) — long tail

**Provenance:** llama-cpp @ `713fee7f` · `ggml/src/ggml-cuda/dsv4-hc.cu` L36–L103 (`dsv4_hc_comb_f32`, abridged) + L104 (`_pre`) + L150 (`_post`) · license MIT · language CUDA C++ · backend CUDA · status verified-source, abridged.

The README long-tail name `dsv4-hc` (DeepSeek-V4 hyper-connections) maps to three kernels (comb/pre/post). The Vulkan `dsv4_hc_pre/post/comb.comp` and OpenCL `dsv4_hc.cl` are twins. Recorded because the README lists this name explicitly.

```cuda
static __global__ void dsv4_hc_comb_f32(
        const float * mixes,
        const float * scale,
        const float * base,
        float * dst,
        int64_t n_tokens,
        int64_t sm0,
        int64_t sm1,
        int64_t ss0,
        int64_t sb0,
        int64_t sd0,
        int64_t sd1,
        int64_t sd2,
        float eps,
        int32_t n_iter) {
    constexpr int comb_offset = 2*DSV4_HC;

    ggml_cuda_pdl_lc();
    const int64_t it = (int64_t) blockIdx.x * blockDim.x + threadIdx.x;

    if (it >= n_tokens) {
        return;
    }

... [abridged: truncated at 24 lines of excerpt] ...
```

**Family fields:** DSV4 hyper-connections: comb/pre/post; CUDA/Vulkan/OpenCL.

**Annotations:**

- Three kernels: comb/pre/post.
- Vulkan/OpenCL twins.
- Not checked: full bodies.

### LIN-12. llama.cpp `inkling2` + `count-equal` + `cross-entropy-loss` — long tail

**Provenance:** llama-cpp @ `713fee7f` · `ggml/src/ggml-cuda/inkling2.cu`, `count-equal.cu`, `cross-entropy-loss.cu` (+ Vulkan/OpenCL twins; inventory; not excerpted — `not-checked`) · license MIT · languages CUDA/SPIR-V/OpenCL · status verified-source (files exist); bodies not excerpted.

Additional llama.cpp CUDA kernels relevant to linear-attention/training workloads: `inkling2` (Inkling2 model op), `count-equal` (count of equal elements, used in MoE routing), `cross-entropy-loss` (training loss). Recorded as inventory evidence for the long-tail scan.

*No code block — see notes.*

**Family fields:** Long tail: inkling2/count-equal/cross-entropy-loss.

**Annotations:**

- Inventory is the evidence; kernels.md records these files.
- Not checked: bodies.


## Quantize / dequantize + cast + copy + layout

Canonical row: [`kernels.md` § Quantize / dequantize](kernels.md) and § Copy / convert / cast. Quantization (FP8/FP4/INT8/INT4 + block scaling + packing), dtype conversion, copy/transpose/layout. Source-present across CUDA, SYCL, Vulkan, OpenCL, Metal, WebGPU, Triton, and the vendor backends. The quantize family overlaps the quantized-matvec family (QMM) where dequantization is fused into GEMM.

### QUANT-1. llama.cpp CUDA quantize kernels (`quantize.cu` — Q8_1, NVFP4, MXFP4)

**Provenance:** llama-cpp @ `713fee7f` · `ggml/src/ggml-cuda/quantize.cu` L87–L160 (`quantize_q8_1`, abridged) + L161–L230 (`quantize_mmq_nvfp4`) + L369 (`quantize_mmq_mxfp4`) + L489 (`quantize_mmq_q8_1`) · license MIT · language CUDA C++ · backend CUDA · status verified-source, abridged.

Activation quantization kernels: `quantize_q8_1` (per-row/per-block Q8_1 with amax reduction), `quantize_mmq_nvfp4`/`quantize_mmq_mxfp4` (block-scaled FP4 for the NVFP4/MXFP4 matmul paths), `quantize_mmq_q8_1`. These feed the quantized GEMM (GEMM-2/QMM). The packing (4-bit pairs into bytes) and scale computation are source-present. The SYCL/Vulkan/OpenCL twins (`quantize.hpp`, `quantize_q8_1.comp`, `quant_a_q8_1.cl`) implement equivalent quantization.

```cuda
static __global__ void quantize_q8_1(
        const src_t * x_ptr, void * vy_ptr,
        const int64_t ne00, const int64_t s01, const int64_t s02, const int64_t s03,
        const int64_t ne0, const uint32_t ne1, const uint3 ne2) {
    ggml_cuda_pdl_lc();
    const src_t * GGML_CUDA_RESTRICT x  = x_ptr;
    void        * GGML_CUDA_RESTRICT vy = vy_ptr;
    const int64_t i0 = (int64_t)blockDim.x*blockIdx.x + threadIdx.x;

    if (i0 >= ne0) {
        return;
    }

    const int64_t i3 = fastdiv(blockIdx.z, ne2);
    const int64_t i2 = blockIdx.z - i3*ne2.z;
    const int64_t i1 = blockIdx.y;

    const int64_t & i00 = i0;
    const int64_t & i01 = i1;
    const int64_t & i02 = i2;
    const int64_t & i03 = i3;

    const int64_t i_cont = ((i3*ne2.z + i2) * ne1 + i1) * ne0 + i0;

... [abridged: truncated at 24 lines of excerpt] ...
```

**Family fields:** Quantization: Q8_1/NVFP4/MXFP4; block scaling; packing; amax reduction.

**Annotations:**

- amax reduction → scale → quantize; per-row or per-block.
- NVFP4/MXFP4 block-scaled FP4 quantization source-present.
- Not checked: MXFP4 variant, other backends.

### QUANT-2. llama.cpp CUDA FP8 quantization (`fp8.cu`)

**Provenance:** llama-cpp @ `713fee7f` · `ggml/src/ggml-cuda/fp8.cu` L56–L110 (`quantize_fp8_e4m3`, abridged) + L29 (`fp8_amax_partials`) + L42 (`fp8_amax_final`) · license MIT · language CUDA C++ · backend CUDA · status verified-source, abridged.

FP8 E4M3 quantization with a two-stage amax reduction (partials → final), then scale + cast. The `fp8_amax_partials`/`fp8_amax_final` pair is the standard two-pass amax pattern. This is the source-present FP8 quantization for the F8_E4M3 weight/activation path (the `ggml_cuda_mm_weight_scale_fusable` check in `fusion.cu` keys off `GGML_TYPE_F8_E4M3`).

```cuda
static __global__ void quantize_fp8_e4m3(
        const src_t * __restrict__ x, uint8_t * __restrict__ y, const float * __restrict__ amax,
        float * __restrict__ scale, int64_t ne0, int64_t ne1, int64_t ne2, int64_t ne, int64_t s1, int64_t s2, int64_t s3) {
    const int64_t i = (int64_t) blockIdx.x*blockDim.x + threadIdx.x;
    if (i >= ne) {
        return;
    }

    int64_t tmp = i / ne0;
    const int64_t i0 = i - tmp*ne0;
    const int64_t i1 = tmp % ne1;
    tmp /= ne1;
    const int64_t i2 = tmp % ne2;
    const int64_t i3 = tmp / ne2;

    const float d = *amax > 0.0f ? *amax / 448.0f : 1.0f;
    y[i] = ggml_cuda_fp32_to_f8_e4m3(ggml_cuda_cast<float>(x[i0 + i1*s1 + i2*s2 + i3*s3]) / d);
    if (i == 0) {
        *scale = d;
    }
}

// src1 (F32 or BF16) to FP8 with one scale for the whole tensor: amax / 448
template <typename src_t>
... [abridged: truncated at 24 lines of excerpt] ...
```

**Family fields:** FP8 E4M3 quantization; two-stage amax; block/per-tensor scale.

**Annotations:**

- Two-stage amax (partials → final) then scale+cast.
- Feeds F8_E4M3 matmul path.
- Not checked: dequant direction.

### QUANT-3. llama.cpp Vulkan dequant + quantize shaders

**Provenance:** llama-cpp @ `713fee7f` · `ggml/src/ggml-vulkan/vulkan-shaders/dequant_q4_k.comp` L10–L50 + `quantize_q8_1.comp` L121–L127 + `dequant_funcs.glsl` (783 lines, inventory) + `copy_from_quant.comp`/`copy_to_quant.comp` (abridged) · license MIT · language SPIR-V GLSL · backend Vulkan · status verified-source, abridged.

The Vulkan backend has a `dequant_*.comp` family (one per quant type: q4_k, q6_k, q8_0, iq*_*, mxfp4, nvfp4, f8_e4m3, tq*_*) plus `quantize_q8_1.comp` and copy-from/to-quant shaders. The `dequant_funcs.glsl` shared library (783 lines) holds the dequantization math. kernels.md records the dequant family under Vulkan quantize/dequant.

```c
void main() {
    [[unroll]] for (uint wgy = 0; wgy < 256; wgy++) {
        const uint ib = gl_WorkGroupID.x * 256 + wgy;
        if (ib >= p.nel / QUANT_K) {
            return;
        }

        const uint tid = gl_LocalInvocationID.x;
        const uint il = tid / 8;
        const uint ir = tid % 8;
        const uint is = 2 * il;
        const uint n = 4;

        const FLOAT_TYPE dall = FLOAT_TYPE(data_a[ib].dm.x);
        const FLOAT_TYPE dmin = FLOAT_TYPE(data_a[ib].dm.y);

        const uint y_idx = ib * QUANT_K + 64 * il + n * ir;
        const uint qs_idx = 32*il + n * ir;

        uint scidx0 = (is < 4) ? is : (is + 4);
        uint scidx1 = (is < 4) ? is : (is - 4);
        uint scidxmask1 = (is < 4) ? 0x30 : 0xC0;
        uint scidxshift1 = (is < 4) ? 0 : 2;
        uint mbidx0 = is + 4;
... [abridged: truncated at 24 lines of excerpt] ...
```

**Family fields:** Dequant/quantize: per-type Vulkan shaders; shared GLSL math library.

**Annotations:**

- Per-quant-type dequant shaders sharing `dequant_funcs.glsl`.
- copy_from/to_quant handle layout/cast.
- Not checked: full dequant_funcs library.

### QUANT-4. llama.cpp OpenCL cvt + quantize

**Provenance:** llama-cpp @ `713fee7f` · `ggml/src/ggml-opencl/kernels/cvt.cl` L133–L175 (`kernel_convert_bf16_to_f16`, abridged) + `quant_a_q8_1.cl` + `moe_reorder_quant_a_q8_1.cl` (inventory; not excerpted) · license MIT · language OpenCL C · backend OpenCL · status verified-source, abridged.

OpenCL dtype conversion (`cvt.cl`: bf16→f16 and related) and activation quantization (`quant_a_q8_1.cl`, `moe_reorder_quant_a_q8_1.cl` for MoE). Recorded for the OpenCL quantize/cast row.

```c
kernel void kernel_convert_bf16_to_f16(
    global const ushort * src,
    global half * dst,
    ulong off_dst,
    ulong n
) {
    uint i = get_global_id(0);
    if (i >= n) {
        return;
    }

    dst[i + off_dst] = (half) as_float((uint) src[i] << 16);
}

//------------------------------------------------------------------------------
// f16 to bf16
//------------------------------------------------------------------------------
kernel void kernel_convert_f16_to_bf16(
    global const half * src,
    ulong off_src,
    global ushort * dst,
    ulong n
) {
    uint i = get_global_id(0);
... [abridged: truncated at 24 lines of excerpt] ...
```

**Family fields:** Cast/quantize: OpenCL; bf16↔f16; Q8_1 activation quant.

**Annotations:**

- cvt.cl: dtype conversion kernels.
- quant_a_q8_1 / moe_reorder_quant: activation quantization.
- Not checked: full bodies.

### QUANT-5. MLX Metal quantized/dequantized kernels

**Provenance:** mlx @ `85e9a4ea` · `mlx/backend/metal/kernels/quantized.metal` (instantiation macros) + `quantized.h` (§QMM-7) + `fp_quantized.metal` + `fp_quantized_nax.metal` (inventory; not excerpted beyond §QMM-7) · license MIT · language Metal · backend Metal (Apple) · status verified-source; bodies not excerpted beyond the header.

MLX quantization: `quantized.metal` generates affine quantize/dequantize/qmv/qmm kernels via instantiation macros (§QMM-7 shows the `load_vector` unpack template); `fp_quantized.metal`/`fp_quantized_nax.metal` add FP8/FP4 (NAX = new-architecture) paths. Recorded for the Metal quantize row.

*No code block — see notes.*

**Family fields:** Quantize/dequant: Metal; 1–8-bit + FP8/FP4; instantiation macros.

**Annotations:**

- Instantiation-macro pattern (see §QMM-7).
- FP8/FP4 variants in separate files.
- Not checked: full bodies.

### QUANT-6. llama.cpp CUDA convert + cpy (cast/copy/layout)

**Provenance:** llama-cpp @ `713fee7f` · `ggml/src/ggml-cuda/convert.cu` (755 lines) + `cpy.cu` (661 lines) + `ggml/src/ggml-sycl/convert.cpp`/`cpy.cpp` + `ggml/src/ggml-metal/kernels/quantize.metal` L5–L40 (`kernel_cpy_t_t`) (inventory/abridged) · license MIT · languages CUDA/SYCL/Metal · status verified-source; bodies not excerpted (large files).

The convert/cpy family handles dtype conversion and copy/layout across backends. The Metal `quantize.metal` `kernel_cpy_t_t` (L6) is a type-converting copy template. Recorded as inventory evidence for the cast/copy row; kernels.md records `convert.cu`, `cpy.cu`, `cpy.cpp`, `convert.cpp` under copy/convert/cast.

*No code block — see notes.*

**Family fields:** Cast/copy/layout: dtype conversion; type-converting copy templates.

**Annotations:**

- convert.cu/cpy.cu are large (755/661 lines); not excerpted.
- Metal kernel_cpy_t_t template (type-converting copy).
- Not checked: full bodies.


## Elementwise + reductions + scans

Canonical rows: [`kernels.md` § Elementwise add/mul/scale](kernels.md), § Reductions, § Cumsum / scans. Broadcasting, scale, residual, sum/mean/argmax/cumsum/scan. Source-present across CUDA, SYCL, Vulkan, OpenCL, WebGPU, Metal, Triton, and CPU.

### EW-1. llama.cpp CUDA binbcast (broadcast binary op)

**Provenance:** llama-cpp @ `713fee7f` · `ggml/src/ggml-cuda/binbcast.cu` L35–L106 (`k_bin_bcast`, abridged) + L107 (`k_bin_bcast_unravel`) + L372 (`k_repeat_back`) · license MIT · language CUDA C++ · backend CUDA · status verified-source, abridged.

The broadcast binary-op kernel (add/mul/div/etc. with broadcasting): `k_bin_bcast` handles the general broadcast case, `k_bin_bcast_unravel` the unraveled-index case, `k_repeat_back` the reverse (repeat) direction. The SYCL twin (`binbcast.cpp`) and WebGPU `binary.wgsl` (§EW-4) implement equivalent broadcasting. This is the "binbcast/binary/broadcasting" family the README lists.

```cuda
static __global__ void k_bin_bcast(const src0_t *         src0,
                                   const src1_t *         src1,
                                   dst_t *                dst,
                                   const uint32_t         ne0,
                                   const uint32_t         ne1,
                                   const uint32_t         ne2,
                                   const uint3            ne3,
                                   const uint3            ne10,
                                   const uint3            ne11,
                                   const uint3            ne12,
                                   const uint3            ne13,
                                 /*const uint32_t         s0,*/
                                   const uint32_t         s1,
                                   const uint32_t         s2,
                                   const uint32_t         s3,
                                   const uint32_t         s00,
                                   const uint32_t         s01,
                                   const uint32_t         s02,
                                   const uint32_t         s03,
                                   const uint32_t         s10,
                                   const uint32_t         s11,
                                   const uint32_t         s12,
                                   const uint32_t         s13,
                                   src1_ptrs... src1s) {
... [abridged: truncated at 24 lines of excerpt] ...
```

**Family fields:** Elementwise binary: broadcasting; index unravel; repeat-back.

**Annotations:**

- Broadcast binary op with index unraveling.
- Reverse (repeat-back) variant.
- Not checked: op selection (host-side template dispatch).

### EW-2. llama.cpp CUDA clamp / roll / mean / sumrows / cumsum

**Provenance:** llama-cpp @ `713fee7f` · `ggml/src/ggml-cuda/clamp.cu` L9–L67 (`op_clamp_kernel`, full) + `roll.cu` L14–L71 (`roll_f32_cuda`, full) + `mean.cu` L9 (`divide_by_count`) + `sumrows.cu` (60 lines) + `cumsum.cu` L86–L140 (`cumsum_kernel`, abridged) + `sum.cu` + `scale.cu` + `fill.cu` + `pad.cu` + `upscale.cu` (inventory; not excerpted) · license MIT · language CUDA C++ · backend CUDA · status verified-source, abridged.

The elementwise/reduction/scans family: `op_clamp_kernel` (clamp with mask), `roll_f32_cuda` (roll/rotate), `divide_by_count` (mean finalize), `sumrows`/`sum` (row reductions), `cumsum_kernel` (prefix scan, with CUB variant at L12), plus scale/fill/pad/upscale. The README long-tail names `clamp`, `roll`, `fill`, `pad`, `upscale`, `sum`, `mean`, `sumrows`, `cumsum`, `scan` map here. The WebGPU `binary.wgsl`/`scale.wgsl`/`cumsum.wgsl`/`sum_rows.wgsl` and Vulkan `scale.comp`/`fill.comp`/`sum_rows.comp`/`cumsum*.comp` are twins.

```cuda
static __global__ void op_clamp_kernel(const T * x, T * dst, const T min, const T max, const uint32_t k,
        const uint3 ne0, const uint3 ne1, const uint3 ne2,
        const uint32_t s01, const uint32_t s02, const uint32_t s03,
        const uint32_t s1,  const uint32_t s2,  const uint32_t s3) {
    const uint32_t i = blockDim.x*blockIdx.x + threadIdx.x;

    if (i >= k) {
        return;
    }

    const uint2 d0 = fast_div_modulo(i,    ne0); // <i / ne0, i0>
    const uint2 d1 = fast_div_modulo(d0.x, ne1); // <i / (ne0*ne1), i1>
    const uint2 d2 = fast_div_modulo(d1.x, ne2); // <i3, i2>

    const size_t i_src = d0.y + size_t(d1.y)*s01 + size_t(d2.y)*s02 + size_t(d2.x)*s03;
    const size_t i_dst = d0.y + size_t(d1.y)*s1  + size_t(d2.y)*s2  + size_t(d2.x)*s3;

    dst[i_dst] = (T)op_clamp((float)x[i_src], (float)min, (float)max);
}

template <class T>
static void clamp_cuda(const T * x, T * dst, const T min, const T max, const ggml_tensor * src0, const ggml_tensor * t, cudaStream_t stream) {
    const int64_t k  = ggml_nelements(src0);
    const size_t  ts = sizeof(T);
... [abridged: truncated at 24 lines of excerpt] ...
```

**Family fields:** Elementwise/reductions/scans: clamp/roll/mean/sum/cumsum/scale/fill/pad; CUDA+WebGPU+Vulkan.

**Annotations:**

- clamp/roll/mean/sumrows/cumsum/sum/scale/fill/pad/upscale all source-present.
- CUB-backed cumsum variant (L12).
- Not checked: individual bodies beyond clamp/roll/cumsum.

### EW-3. Triton reduce (sum/mean/max/argmax, `triton_kernels/reduce.py`)

**Provenance:** triton @ `a75aa4e5` · `python/triton_kernels/triton_kernels/reduce.py` L349–L430 (§SM-3) + L236 (`_create_row_idxs`) · license MIT · language Triton Python · backend Triton · status verified-source; see §SM-3.

Cross-reference: the Triton reduce machinery (softmax/sum/mean/max/argmax) is excerpted as §SM-3. The `_create_row_idxs` kernel supports masked row reduction; opt flags select the reduction.

*No code block — see notes.*

**Family fields:** Reductions: Triton; sum/mean/max/argmax; masked.

**Annotations:**

- See §SM-3.

### EW-4. llama.cpp WebGPU binary + scale

**Provenance:** llama-cpp @ `713fee7f` · `ggml/src/ggml-webgpu/wgsl-shaders/binary.wgsl` L104–L160 (`op`, abridged) + `scale.wgsl` + `unary.wgsl` + `row_norm.wgsl` + `group_norm.wgsl` (inventory; not excerpted) · license MIT · language WGSL · backend WebGPU · status verified-source, abridged.

The WebGPU elementwise family: `binary.wgsl` (broadcast binary op via the `op` function overloads), `scale.wgsl`, `unary.wgsl`, plus norm shaders. Recorded for the WebGPU elementwise row; kernels.md records `binary.wgsl`, `scale.wgsl`, `unary.wgsl` under elementwise.

```wgsl
fn op(a: DataType, b: DataType) -> DataType {
#ifdef OP_ADD
    return a + b;
#elif defined(OP_SUB)
    return a - b;
#elif defined(OP_MUL)
    return a * b;
#elif defined(OP_DIV)
    return a / b;
#endif
}

fn update(dst_i: u32, src0_i: u32, src1_i: u32) {
#ifdef SRC_OVERLAP
    let result = op(merged_src[src0_i], merged_src[src1_i]);
#else
    let result = op(src0[src0_i], src1[src1_i]);
#endif

#ifdef INPLACE
    src0[src0_i] = result;
#elif defined(OVERLAP)
    src1[src1_i] = result;
#else
... [abridged: truncated at 24 lines of excerpt] ...
```

**Family fields:** Elementwise: broadcasting binary/scale/unary; WebGPU.

**Annotations:**

- `op(a, b)` overloads implement the binary op set.
- scale/unary/row_norm/group_norm siblings.
- Not checked: full bodies.

### EW-5. llama.cpp Vulkan + OpenCL elementwise/reductions

**Provenance:** llama-cpp @ `713fee7f` · `ggml/src/ggml-vulkan/vulkan-shaders/scale.comp` + `fill.comp` + `sum_rows.comp` + `sum_rows.glsl` + `cumsum*.comp` + `generic_binary_head.glsl` + `generic_unary_head.glsl` + `ggml/src/ggml-opencl/kernels/add.cl`/`mul.cl`/`clamp.cl`/`scale.cl`/`sum_rows.cl`/`cumsum.cl`/`repeat.cl`/`arange.cl` (inventory; not excerpted) · license MIT · languages SPIR-V GLSL / OpenCL C · status verified-source (files exist); bodies not excerpted.

Vulkan and OpenCL carry the elementwise/reduction family via generic head includes (`generic_binary_head.glsl`, `generic_unary_head.glsl`) and per-op shaders. Recorded as inventory evidence; kernels.md records these under elementwise/reductions.

*No code block — see notes.*

**Family fields:** Elementwise/reductions: Vulkan+OpenCL; generic head includes.

**Annotations:**

- Generic head includes parameterize binary/unary ops.
- Not checked: bodies.


## Collectives (all-reduce / all-gather / reduce-scatter / all-to-all / broadcast)

Canonical doc: [`collectives.md`](collectives.md) — this section cross-references rather than duplicating it. Source-present collective device code: NCCL (`prims_ll.h` LL protocol, `prims_simple.h`, symmetric kernels), RCCL (ROCm fork — `prims_ll.h` differs from NCCL's), MSCCL (Microsoft, ring/tree device code), DeepEP (expert-parallel dispatch/combine), llama.cpp allreduce (intra-node), PyTorch/DeepSpeed comm. Backend + topology + message-size + latency/bandwidth details live in `collectives.md`; reduction-numeric ordering is the key correctness concern recorded there.

### COLL-1. NCCL LL protocol primitives (`prims_ll.h` — readLL/storeLL)

**Provenance:** nccl @ `351f33fd` · `src/device/prims_ll.h` L102–L160 (`readLL`/`storeLL`/`load`/`store`, abridged) · license Apache-2.0 w/ NVIDIA terms · language CUDA C++ (device) · backend CUDA (also ROCm via RCCL) · status verified-source, abridged.

The NCCL Low-Latency (LL) protocol: each 8-byte payload word is paired with a 4-byte flag (`ncclLLFifoLine`), and `readLL` spin-waits on the flag via `ld.volatile.global.v4.u32` inline PTX. This flag-in-line protocol avoids a separate fence per message (the latency/bandwidth tradeoff is documented in `collectives.md`). The `readLLBeginAll`/`readLLFinish` batch variants reduce spin overhead. RCCL's `prims_ll.h` differs (see COLL-2).

```cuda
  __device__ uint64_t readLL(int offset, int i) {
    union ncclLLFifoLine* src = recvPtr(i) + offset;
    uint32_t flag = recvFlag(i);
    uint32_t data1, flag1, data2, flag2;
    int spins = 0;
    do {
      asm volatile("ld.volatile.global.v4.u32 {%0,%1,%2,%3}, [%4];"
                   : "=r"(data1), "=r"(flag1), "=r"(data2), "=r"(flag2)
                   : "l"(&src->i4)
                   : "memory");
      if (checkAbort(abort, 1, spins)) break;
    } while ((flag1 != flag) || (flag2 != flag));
    uint64_t val64 = data1 + (((uint64_t)data2) << 32);
    return val64;
  }

  template <int BeginIx>
  __device__ void readLLBeginAll(int offset, ncclLLFifoLine (&line)[MaxRecv ? MaxRecv : 1]) {
    NVCC_PRAGMA_UNROLL_AUTO
    for (int i = BeginIx; i < MaxRecv; i++) {
      // Yes, for some template arguments this code will be unreachable.  That's fine.
      // coverity[dead_error_line]
      if (i < fan.nrecv()) {
        union ncclLLFifoLine* src = recvPtr(i) + offset;
... [abridged: truncated at 24 lines of excerpt] ...
```

**Family fields:** Collective: LL protocol; flag-in-line; volatile spin; reduction-numeric ordering per collectives.md.

**Annotations:**

- Flag-in-line: payload+flag in one 16-byte line; spin on flag.
- Inline PTX `ld.volatile.global.v4.u32` for the volatile read.
- Batch variants (BeginAll/Finish) for multi-recv.
- Cross-ref `collectives.md` for topology/message-size/bandwidth.

### COLL-2. RCCL LL primitives (ROCm fork — differs from NCCL)

**Provenance:** rccl @ `57e58688` · `src/device/prims_ll.h` L102–L160 (`abridged`) · license MIT (Modifications) · language HIP C++ (device) · backend ROCm · status verified-source, abridged.

RCCL is AMD's ROCm fork of NCCL; its `prims_ll.h` differs from NCCL's (`diff -q` confirms divergence). The LL protocol structure is the same family, but ROCm-specific memory ordering/synchronization details differ. Recorded so the ROCm collectives row is source-backed; `collectives.md` carries the canonical comparison.

```cuda
  }

  inline __device__ void waitSend(int nbytes) {
#if defined(ENABLE_NPKIT) && defined(ENABLE_NPKIT_EVENT_PRIM_LL_WAIT_SEND_ENTRY)
    if (tid == 0) {
      NpKit::CollectGpuEvent(NPKIT_EVENT_PRIM_LL_WAIT_SEND_ENTRY, nbytes, 0, NPKIT_GET_GPU_TIMESTAMP(),
          ncclShmem.comm.npKitEventCollectContexts + npKitCtxIdx);
    }
#endif
    if (sendConnHeadPtr) {
      int spins = 0;
      while (sendConnHeadCache + NCCL_STEPS < sendConnHead + 1) {
        __builtin_amdgcn_s_sleep(1);
        sendConnHeadCache = atomicAdd((unsigned long long *)sendConnHeadPtr, 0);
        if (checkAbort(abort, 1, spins)) break;
      }
      if (sendConnFifo) {
        int size = ((sendConnHead & NCCL_LL_CLEAN_MASK) == NCCL_LL_CLEAN_MASK) ? stepLines*sizeof(union ncclLLFifoLine) : nbytes;
        sendConnFifo[sendConnHead%NCCL_STEPS].size = size;
      }
      sendConnHead += 1;
    }
    barrier();
#if defined(ENABLE_NPKIT) && defined(ENABLE_NPKIT_EVENT_PRIM_LL_WAIT_SEND_EXIT)
... [abridged: truncated at 24 lines of excerpt] ...
```

**Family fields:** Collective: ROCm LL fork; differs from NCCL.

**Annotations:**

- Fork of NCCL LL; file differs from NCCL (verified via diff).
- ROCm memory-ordering differences (not detailed here; cross-ref collectives.md).
- Not checked: divergence details.

### COLL-3. MSCCL ring all-reduce device code (`all_reduce.h`)

**Provenance:** msccl @ `ed4d30a8` · `src/collectives/device/all_reduce.h` L15–L100 (`runRing`, abridged) + `prims_ll.h` L9+ + `src/collectives/device/all_reduce.cu` (inventory) · license MIT + NVIDIA contributions · language CUDA C++ (device) · backend CUDA · status verified-source, abridged.

MSCCL (Microsoft Collective Communication Library) ships hand-written ring/tree all-reduce device code: `runRing` (L15) implements the ring algorithm with chunked send/recv; `runTreeUpDown`/`runTreeSplit` (L103/L183) the tree variants. The `Primitives` template (`prims_ll.h` L9) mirrors NCCL's primitive abstraction. Recorded for the CUDA collectives row; `collectives.md` carries the canonical treatment.

```cuda
  __device__ __forceinline__ void runRing(ncclWorkElem *args) {
    const int tid = threadIdx.x;
    const int nthreads = args->header.nWarps*WARP_SIZE;
    const int bid = args->bid;
    const int nChannels = args->nChannels;
    ncclRing *ring = &ncclShmem.channel.ring;
    int ringIx = ring->index;
    const ssize_t chunkSize = int(Proto::calcBytePerStep()/sizeof(T) * (Proto::Id == NCCL_PROTO_SIMPLE ? ALLREDUCE_CHUNKSTEPS : 1));
    const int nranks = ncclShmem.comm.nRanks;
    const ssize_t loopSize = nChannels*nranks*chunkSize;
    const ssize_t size = args->count;

    NPKIT_GPU_SYNC_TIME(bid, tid);

    int minChunkSize;
    if (Proto::Id == NCCL_PROTO_LL)
      minChunkSize = nthreads*(Proto::calcBytePerGrain()/sizeof(T));
    if (Proto::Id == NCCL_PROTO_LL128) {
      // We should not need the final /2 but it makes performance much, much smoother. Might be a bug somewhere.
      minChunkSize = nthreads*(Proto::calcBytePerGrain()/sizeof(T))/2;
    }
    Primitives<T, RedOp, FanSymmetric<1>, 1, Proto, 0> prims
      (tid, nthreads, &ring->prev, &ring->next, args->sendbuff, args->recvbuff, args->redOpArg);

... [abridged: truncated at 24 lines of excerpt] ...
```

**Family fields:** Collective: ring/tree all-reduce; MSCCL device code.

**Annotations:**

- Ring + tree (up-down, split) all-reduce device code.
- Primitives template mirrors NCCL abstraction.
- Cross-ref collectives.md.

### COLL-4. DeepEP expert-parallel dispatch/combine (`dispatch.cuh` + `combine.cuh`)

**Provenance:** deep-ep @ `091d5083` · `deep_ep/include/deep_ep/impls/ep/dispatch.cuh` L17–L90 (`dispatch_impl`, abridged) + `combine.cuh` + `hybrid_dispatch.cuh`/`hybrid_combine.cuh` + `csrc/kernels/ep/*.hpp` (host launchers) + `csrc/kernels/comm/symmetric.hpp` · license MIT · language CUDA C++ · backend CUDA (NVLink/RDMA) · status verified-source, abridged.

DeepEP's expert-parallel dispatch/combine kernels: `dispatch_impl` (templated on `kIsScaleupNVLink`, thread layout with notify warps + dispatch warps, shared-memory token buffers) scatters tokens to experts; `combine.cuh` gathers/reduces results back. The hybrid variants add NVLink+RDMA hierarchical paths. This is the MoE all-to-all collective; `collectives.md` and `kernels.md` carry the canonical rows. The `csrc/kernels/ep/dispatch.hpp` host launcher sets `.cooperative = true` (L130).

```cuda
template <bool kIsScaleupNVLink,
          bool kDoCPUSync,
          bool kReuseSlotIndices,
          int kNumSMs,
          int kNumNotifyWarps, int kNumDispatchWarps,
          int kNumRanks,
          int kNumHiddenBytes, int kNumSFPacks,
          int kNumMaxTokensPerRank,
          int kNumExperts, int kNumTopk, int kExpertAlignment,
          int kNumQPs, int64_t kNumTimeoutCycles,
          int kNumNotifyThreads = kNumNotifyWarps * 32,
          int kNumDispatchThreads = kNumDispatchWarps * 32,
          int kNumThreads = kNumNotifyThreads + kNumDispatchThreads,
          typename team_t = std::conditional_t<kIsScaleupNVLink, ncclTeamTagLsa, ncclTeamTagWorld>>
__global__ void __launch_bounds__(kNumThreads, 1)
dispatch_impl(
    void* x, sf_pack_t* sf, topk_idx_t* topk_idx, float* topk_weights,
    int* cumulative_local_expert_recv_stats,
    int* psum_num_recv_tokens_per_scaleup_rank,
    int* psum_num_recv_tokens_per_expert,
    int* num_unaligned_recv_tokens_per_expert,
    int* dst_buffer_slot_idx,
    const int num_tokens,
    const int sf_token_stride, const int sf_hidden_stride,
... [abridged: truncated at 24 lines of excerpt] ...
```

**Family fields:** Collective/EP: dispatch+combine; NVLink/RDMA; cooperative launch.

**Annotations:**

- Notify warps + dispatch warps split; smem token buffers.
- Hybrid NVLink+RDMA variants.
- Cooperative launch (host-side L130).
- Cross-ref collectives.md / kernels.md.

### COLL-5. llama.cpp CUDA intra-node all-reduce (`allreduce.cu`)

**Provenance:** llama-cpp @ `713fee7f` · `ggml/src/ggml-cuda/allreduce.cu` L110–L180 (`ggml_cuda_ar_kernel`, abridged) + L211 (`ggml_cuda_ar_add_kernel`) · license MIT · language CUDA C++ · backend CUDA · status verified-source, abridged.

llama.cpp's custom intra-node all-reduce (the `GGML_CUDA_NCCL` feature switch in kernels.md gates an NCCL path; this file is the custom path). Two kernels: `ggml_cuda_ar_kernel` (reduce) and `ggml_cuda_ar_add_kernel` (add). Recorded for the CUDA collectives row; the RCCL/NCCL/oneCCL/XCCL/Gloo/MPI comparison lives in `collectives.md`.

```cuda
static __global__ void ggml_cuda_ar_kernel(
        const T_dst  *              sendbuf,
        T_dst        *              recvbuf,
        T_wire       * __restrict__ host_mine,
        const T_wire * __restrict__ host_other,
        int                         count,
        int *                       arrival_mine,
        int *                       arrival_other,
        int                         token) {

    // Vector unit for the wire type, sized to the arch's widest single-instruction
    // copy (16 B on Volta+).  Each phase-1 iter writes one vector to host memory;
    // each phase-3 iter reads one and produces ELEMS_PER_VEC sums.
    constexpr int ELEMS_PER_VEC = ggml_cuda_get_max_cpy_bytes() / sizeof(T_wire);
    constexpr int ARRIVAL_INTS  = (int)(GGML_CUDA_AR_ARRIVAL_STRIDE / sizeof(int));

    const int tid       = threadIdx.x;
    const int nt        = blockDim.x;
    const int bid       = blockIdx.x;
    const int gtid      = bid * nt + tid;
    const int gnt       = gridDim.x * nt;
    const int count_vec = count / ELEMS_PER_VEC;
    const int tail      = count_vec * ELEMS_PER_VEC;

... [abridged: truncated at 24 lines of excerpt] ...
```

**Family fields:** Collective: intra-node all-reduce; custom + NCCL path.

**Annotations:**

- Custom all-reduce (reduce + add kernels).
- NCCL path gated by GGML_CUDA_NCCL (kernels.md).
- Cross-ref collectives.md.

### COLL-6. Collectives on other backends (no-snippet-found / delegated)

**Provenance:** various — WebGPU: no collectives in clone (`no-snippet-found`); TFLite CL: no collectives; MPS: nonblocking isend/irecv (findings.md `9311fd559`); Triton: `triton_kernels/distributed.py` (all_gather/reduce_scatter, inventory); Gloo/MPI/UCC: PyTorch/DeepSpeed host-side (not kernel source); HCCL: CANN vendor (Ascend); Gaudi CCL: Habana vendor.

Per README step 13, collectives are cross-referenced to `collectives.md` rather than duplicated. This row records the backend coverage status: CUDA (NCCL/RCCL/MSCCL/DeepEP/llama.cpp), ROCm (RCCL), Triton (distributed.py), CPU (Gloo/MPI host-side), NPU (HCCL vendor), HPU (Gaudi vendor). WebGPU and TFLite CL have no collective device code in the clones.

*No code block — see notes.*

**Family fields:** See collectives.md; backend coverage status.

**Annotations:**

- Canonical collective treatment: `collectives.md`.
- Backend coverage status recorded here; no duplication.


## Optimizer step (Adam / AdamW / SGD / Lion / LAMB)

Canonical rows: [`kernels.md` § Optimizer step](kernels.md). Adam/AdamW/SGD fused + unfused, CPU + accelerator. Per README: verify source, don't infer fusion from names. Source-present: llama.cpp `opt-step-adamw.cu`/`opt-step-sgd.cu` (CUDA) + `opt-step.cpp` (SYCL) + Vulkan `opt_step_adamw.comp`/`opt_step_sgd.comp`; DeepSpeed `multi_tensor_adam.cu` (CUDA) + `cpu_adam.cpp`/`cpu_adam_impl.cpp` (CPU) + `fused_adam.cpp` (CPU op-builder); PyTorch fused Adam is in Apex/TE (not in clone; `no-snippet-found` here).

### OPT-1. llama.cpp CUDA AdamW optimizer step (`opt-step-adamw.cu`)

**Provenance:** llama-cpp @ `713fee7f` · `ggml/src/ggml-cuda/opt-step-adamw.cu` L6–L78 (`opt_step_adamw_f32`, full file) + `opt-step-sgd.cu` L1–L49 (full) + `ggml/src/ggml-sycl/opt-step.cpp` L1–L131 + Vulkan `opt_step_adamw.comp` L16–L60 / `opt_step_sgd.comp` · license MIT · languages CUDA/SYCL/SPIR-V · backends CUDA/SYCL/Vulkan · status verified-source.

The fused AdamW step: one kernel per parameter tensor updates weights in place (m/v state buffers, bias correction, weight decay, epsilon). The full 78-line file is shown. The SGD twin (`opt-step-sgd.cu`, 49 lines) and the SYCL/Vulkan equivalents implement the same update. Per README, fusion is verified by the kernel body (single kernel doing the full AdamW update), not by name.

```cuda
static __global__ void opt_step_adamw_f32(
    float * __restrict__ x, const float * __restrict__ g, float * __restrict__ g_m, float * __restrict__ g_v,
    const float * __restrict__ pars, const int64_t k) {

    const int64_t i = (int64_t) blockIdx.x*blockDim.x + threadIdx.x;

    if (i >= k) {
        return;
    }

    const float alpha  = pars[0];
    const float beta1  = pars[1];
    const float beta2  = pars[2];
    const float eps    = pars[3];
    const float wd     = pars[4];
    const float beta1h = pars[5];
    const float beta2h = pars[6];

    const float gi = g[i];
    const float gmi = g_m[i]*beta1 +    gi*(1.0f - beta1);
    const float gvi = g_v[i]*beta2 + gi*gi*(1.0f - beta2);

    g_m[i] = gmi;
    g_v[i] = gvi;
... [abridged: truncated at 24 lines of excerpt] ...
```

**Family fields:** Optimizer: fused AdamW/SGD; in-place; state buffers; CUDA/SYCL/Vulkan.

**Annotations:**

- Single fused kernel: full AdamW update (m/v/bias-correction/decay/eps).
- SGD twin + SYCL/Vulkan equivalents.
- Fusion verified by body, not name.

### OPT-2. DeepSpeed multi-tensor Adam (`multi_tensor_adam.cu`) + CPU Adam (`cpu_adam.cpp`)

**Provenance:** deepspeed @ `c5423193` · `csrc/adam/multi_tensor_adam.cu` L33–L129 (`AdamFunctor`, abridged) + L129 (`multi_tensor_adam_cuda`) + `csrc/adam/cpu_adam.cpp` L1–L60 (pybind bindings) + `cpu_adam_impl.cpp` + `csrc/cpu/adam/fused_adam.cpp` + `op_builder/cpu/cpu_adam.py`/`cpu_lion.py`/`fused_adam.py` · license Apache-2.0 · language CUDA C++ / C++ · backends CUDA + CPU · status verified-source, abridged.

DeepSpeed's multi-tensor Adam: the `AdamFunctor` (L34) is a functor applied per-chunk over a list of parameter tensors (one launch per chunk, many tensors — the "multi-tensor" pattern). The CPU path (`cpu_adam.cpp` pybind bindings → `cpu_adam_impl.cpp`) exposes `adam_update`/`adam_update_scaled`/`adam_rollback` and a ZenFlow overlapped variant. The op-builder Python files (`cpu_adam.py`, `cpu_lion.py`, `fused_adam.py`) select implementations at build time. Per README, `FusedAdam`/`FusedLion`/`FusedLamb` names are verified against source where present (the CPU Adam is source-present; the CUDA `FusedLion`/`FusedLamb` are op-builder selections, `not-checked` for kernel bodies).

```cuda
template <typename T, typename index_t>
struct AdamFunctor {
    __device__ __forceinline__ void operator()(int chunk_size,
                                               volatile int* noop_gmem,
                                               TensorListMetadata<4>& tl,
                                               const float beta1,
                                               const float beta2,
                                               const float beta1_correction,
                                               const float beta2_correction,
                                               const float epsilon,
                                               const float lr,
                                               adamMode_t mode,
                                               const float decay)
    {
        // I'd like this kernel to propagate infs/nans.
        // if(*noop_gmem == 1)
        //   return;

        index_t tensor_loc = tl.block_to_tensor[blockIdx.x];

        // potentially use to pass in list of scalar
        // int tensor_num = tl.start_tensor_this_launch + tensor_loc;

        index_t chunk_idx = tl.block_to_chunk[blockIdx.x];
... [abridged: truncated at 24 lines of excerpt] ...
```

**Family fields:** Optimizer: multi-tensor Adam (CUDA+CPU); AdamW/SGD/Lion/LAMB via op-builder; fused verified by source.

**Annotations:**

- Multi-tensor pattern: one functor over many tensors per chunk.
- CPU Adam: pybind bindings + impl + ZenFlow overlapped variant.
- Op-builder selects fused variants at build time.
- Not checked: FusedLion/FusedLamb CUDA kernel bodies.

### OPT-3. Optimizer on other backends (no-snippet-found / vendor)

**Provenance:** PyTorch fused Adam (Apex/TransformerEngine — not in clone; `no-snippet-found`); Ascend NPU fused LAMB/Lion (findings.md `2b14a066b`, vendor ACLNN); Gaudi fused Adam (kernels.md, vendor); MPS FusedAdamKernel.mm (kernels.md, vendor MPS); XLA optimizer fusion (compiler fusion, findings.md).

Per README, optimizer fusion is verified against source where present. The clones carry source-present optimizer kernels for CUDA (llama.cpp, DeepSpeed) and CPU (DeepSpeed); NPU/HPU/MPS optimizer fusion is vendor-side (`no-snippet-found` for kernel source in these clones). Recorded for honest coverage status.

*No code block — see notes.*

**Family fields:** Optimizer: coverage status by backend.

**Annotations:**

- Source-present: CUDA + CPU (llama.cpp, DeepSpeed).
- Vendor/no-source: NPU/HPU/MPS/PyTorch-fused (not in clone).


## Convolution + pooling + im2col

Canonical rows: [`kernels.md` § Conv2D / Conv3D](kernels.md), § Pooling, § im2col / col2im. Conv1D/2D/3D, transposed, depthwise, grouped, strided, padded, dilated; pooling; im2col/col2im. Source-present primarily in llama.cpp (CUDA/SYCL/Vulkan/OpenCL/WebGPU); PyTorch/TFLite delegate to vendor (cuDNN/MIOpen/oneDNN).

### CONV-1. llama.cpp CUDA conv2d (implicit GEMM) + im2col

**Provenance:** llama-cpp @ `713fee7f` · `ggml/src/ggml-cuda/conv2d.cu` L127–L200 (`conv2d_implicit_gemm_f16`, abridged) + L74 (`conv2d_kernel`) + L295 (`conv2d_reduce_split_k`) + `im2col.cu` L7–L60 (`im2col_kernel`, abridged) + L123 (`im2col_3d_kernel`) + `conv2d-dw.cu`/`conv2d-transpose.cu`/`conv3d.cu`/`conv-transpose-1d.cu`/`col2im-1d.cu` (inventory) · license MIT · language CUDA C++ · backend CUDA · status verified-source, abridged.

The conv family: `conv2d_implicit_gemm_f16` (implicit-GEMM conv2d for FP16), `conv2d_kernel` (FP32), `conv2d_reduce_split_k` (split-K reduction), plus depthwise/transposed/3D variants and im2col/col2im. The implicit-GEMM conv routes convolution through the GEMM machinery (the same tiling concepts as §GEMM). The SYCL (`conv2d.cpp`, `conv2d-dw.cpp`, `conv3d.cpp`, `conv2d-transpose.cpp`), Vulkan (`conv2d_mm.comp`, `conv2d_dw.comp`, `conv3d_mm.comp`, `conv_halo.comp`, `im2col.comp`, `col2im_1d.comp`), OpenCL (`conv2d.cl`, `conv2_dw.cl`, `im2col_f32.cl`), and WebGPU (`conv2d.wgsl`, `conv2d_dw.wgsl`, `conv_transpose_1d.wgsl`, `im2col.wgsl`, `col2im_1d.wgsl`) twins complete the set; kernels.md records pooling (`pool1d/pool2d`) under the same backends.

```cuda
static __global__ void conv2d_implicit_gemm_f16(const half * __restrict__ input,
                                                const half * __restrict__ weight,
                                                float * __restrict__ output,
                                                const conv_params P,
                                                const int         split_k,
                                                const uint3       kw_fd,
                                                const uint3       kwkh_fd) {
    using namespace ggml_cuda_mma;
    constexpr int warp_size = ggml_cuda_get_physical_warp_size();
    constexpr int nthreads  = 4 * warp_size;
    constexpr int BM = 64, BN = 64, BK = 64;
    constexpr int AS = BK / 2 + 4;
    constexpr int BS = BN / 2 + 4;
    __shared__ __align__(16) half2 a_s[BM][AS];
    __shared__ __align__(16) half2 b_s[BK][BS];

    const int tid = threadIdx.y * warp_size + threadIdx.x;
    const int iw = int(P.IW), ih = int(P.IH), ow = int(P.OW), oh = int(P.OH);
    const int kw = KW ? KW : int(P.KW), kh = KH ? KH : int(P.KH);
    const int ic = int(P.IC), oc = int(P.OC);
    const int sx = int(P.ST_X), sy = int(P.ST_Y);
    const int dx = int(P.DL_X), dy = int(P.DL_Y);
    const int n = blockIdx.z / split_k, split = blockIdx.z % split_k;
    const int m0 = blockIdx.y * BM, n0 = blockIdx.x * BN;
... [abridged: truncated at 24 lines of excerpt] ...
```

**Family fields:** Convolution: implicit-GEMM + direct; im2col/col2im; depthwise/transposed/3D; CUDA+SYCL+Vulkan+OpenCL+WebGPU.

**Annotations:**

- Implicit-GEMM conv2d (FP16) + FP32 kernel + split-K reduce.
- im2col/col2im present; depthwise/transposed/3D variants.
- Not checked: other backends' bodies.

### CONV-2. Convolution on vendor backends (delegation; no-snippet-found for source)

**Provenance:** PyTorch CUDA conv (cuDNN vendor; `aten/src/ATen/native/cuda/` dispatch only); PyTorch ROCm conv (MIOpen/CK); OpenVINO conv (oneDNN/JIT); Ascend conv (ACLNN vendor); TFLite CL conv (kernels.md records `conv2d.cl` etc.); MPS Convolution.mm (vendor).

Per README, convolution on vendor backends delegates to vendor libraries (cuDNN/MIOpen/oneDNN/ACLNN). No handwritten conv kernel source is present in the clones for those backends (`no-snippet-found` for source); the dispatch/delegation layers are source-present but not kernel code. Recorded for honest coverage status; kernels.md carries the inventory.

*No code block — see notes.*

**Family fields:** Convolution: vendor delegation; coverage status.

**Annotations:**

- Vendor delegation: cuDNN/MIOpen/oneDNN/ACLNN.
- no-snippet-found for handwritten conv source on vendor backends.


## Repo-specific long-tail scan

Per README step 13, the following long-tail names are checked against source. Status per name (source-present / alias / duplicate / abridged / unverified / not-checked / no-snippet-found):

| Long-tail name | Status | Source location(s) |
|---|---|---|
| `fwht` | source-present | llama-cpp `ggml-cuda/fwht.cu` (Fast Walsh-Hadamard transform, §LT-1); Vulkan `fwht.comp`, OpenCL `fwht.cl` |
| `snake` | source-present | llama-cpp `ggml-cuda/snake.cu` (§LT-2); Vulkan `snake.comp` |
| `softcap` | source-present | llama-cpp `ggml-cuda/softcap.cu` (§LT-3); also an attention template param (`Is_softcap`, ATT-1) |
| `solve_tri` | source-present | llama-cpp `ggml-cuda/solve_tri.cu` (§LT-4); Metal `solve_tri.metal`, `tri.metal`; Vulkan `solve_tri.comp`; OpenCL `solve_tri.cl` |
| `out-prod` | source-present | llama-cpp `ggml-cuda/out-prod.cu` (§LT-5); Vulkan `out_prod.comp` |
| `roll` | source-present | llama-cpp `ggml-cuda/roll.cu` (§EW-2); Vulkan `roll.comp` |
| `pad` | source-present | llama-cpp `ggml-cuda/pad.cu`, `pad_reflect_1d.cu`; WebGPU `pad.wgsl` |
| `upscale` | source-present | llama-cpp `ggml-cuda/upscale.cu`; Metal `upscale.metal`; WebGPU `upscale.wgsl`; Vulkan `upscale.comp`; OpenCL `upscale.cl` |
| `fill` | source-present | llama-cpp `ggml-cuda/fill.cu`; WebGPU `memset.wgsl`; Vulkan `fill.comp`; OpenCL `fill.cl` |
| `clamp` | source-present | llama-cpp `ggml-cuda/clamp.cu` (§EW-2); OpenCL `clamp.cl` |
| `lightning-indexer` | source-present | llama-cpp `ggml-cuda/lightning-indexer.cu` (§SPARSE-4); Vulkan `lightning_indexer.comp` |
| `moe-weighted-reduction` | source-present | llama-cpp `ggml-cuda/moe-weighted-reduction.cu` (§LT-6) |
| `count_experts` | source-present | llama-cpp Vulkan `count_experts.comp` (§MOE); OpenCL `count_equal.cl` family |
| `mul_mat_stream_k_fixup` | source-present | llama.cpp Vulkan `mul_mat_stream_k_fixup.comp` (§GEMM-13); CUDA `mmq.cuh` stream-K fixup (GEMM-3) |
| `dsv4-hc` | source-present | llama-cpp `ggml-cuda/dsv4-hc.cu` (§LIN-11); Vulkan `dsv4_hc_*.comp`; OpenCL `dsv4_hc.cl` |
| `gla` | source-present | llama-cpp `ggml-cuda/gla.cu` (§LIN-2); SYCL `gla.cpp`; Vulkan `gla.comp` |
| `hisparse` | no-snippet-found | not found as a file/symbol in the clones under this name; sparse attention covered by §SPARSE (lightning-indexer, fattn-sparse, minimax_sparse) — `hisparse` may be an alias or upstream-only name; `unverified` |
| `batch-copy` | source-present | llama-cpp `ggml-cuda/batch-copy.cu` (§LT-7) |
| `get_rows_back` | source-present | llama-cpp Vulkan `get_rows_back.comp` (§EMB-5) |
| `set_rows` | source-present | llama-cpp `ggml-cuda/set-rows.cu` (§EMB-2); WebGPU/OpenCL/Vulkan twins |
| `add-id` / `add_id` | source-present | llama-cpp `ggml-cuda/add-id.cu`, SYCL/OpenCL/Vulkan twins (§ROPE-10) |
| `tsembd` | source-present | llama-cpp `ggml-cuda/tsembd.cu` (§EMB-3); WebGPU `timestep_embedding.wgsl` |
| `flash_attn` | source-present | flash-attention repo (§ATT-1..3); llama.cpp fattn family (§ATT-4..6); many backends |
| `paged_attention` | source-present | JAX/Pallas `paged_attention/` (§PAGED-3); vLLM cache kernels (§PAGED-1); kernels.md records `paged_attention` under TPU |
| `scan` / `associative_scan` | source-present | llama.cpp cumsum/ssm-scan (§EW-2, §LIN-3); Triton associative scan (Triton language feature; `no-snippet-found` for a dedicated kernel file in triton_kernels) |
| `topk` | source-present | §TOPK family (many backends) |
| `quantize` / `dequant` | source-present | §QUANT family; §QMM |
| `cpy` / `contig_copy` / `copy` | source-present | llama.cpp `cpy.cu`/`cpy.cpp`/`cpy.comp`/`cpy.cl`; Vulkan `contig_copy.comp` (§QUANT-6) |
| `convert` / `cvt` | source-present | llama.cpp `convert.cu`/`convert.cpp`/`cvt.cl` (§QUANT-4/6) |
| `repack` | source-present | llama-cpp `ggml-cpu/repack.cpp` (CPU weight repacking; `not-checked` for body) |
| `cast` | source-present | dtype conversion kernels (§QUANT); PyTorch `cast` ops (vendor/ATen) |
| `transpose` / `roll` / `pad` | source-present | §EW-2 (roll/pad); transpose via layout/stride (no dedicated kernel in llama.cpp; ATen/vendor) |
| `fusion` | source-present | llama-cpp `ggml-cuda/fusion.cu` (§FUSE-1); sycl-tla `xe_visitor.hpp` (§FUSE-6); vLLM fused kernels (§FUSE) |
| `glu` / `geglu` / `reglu` / `gglu` / `swiglu` | source-present | §ACT family (llama.cpp unary.cu, vLLM activation, Triton swiglu); WebGPU `glu.wgsl` |
| `fused_sigmoid_gate_mul` | source-present | vLLM `vllm/kernels/triton/fused_sigmoid_gate_mul.py` (§ACT-4) |
| `fused_pre_fc_norms` | source-present | vLLM `vllm/kernels/triton/fused_pre_fc_norms.py` (§NORM-5) |
| `rms_norm` / `norm` / `RMS_NORM_MUL` / `RMS_NORM_MUL_ROPE` | source-present / partial | §NORM family; `RMS_NORM_MUL`/`RMS_NORM_MUL_ROPE` as ggml op names — `no-snippet-found` for those exact op-name strings in the clones (the WebGPU `rms_norm_mul.wgsl` implements the fused norm+mul; op-name mapping `unverified`) |
| `argmax` / `argsort` / `topk` / `top-k` / `top-k-mask` / `grouped_topk` / `topk-moe` / `topk_radix` | source-present | §TOPK family |
| `gated_delta_net` / `gated-delta-net-mma` | source-present | §LIN-1 |
| `ssm` / `ssm-conv` / `ssm-scan` / `mamba` | source-present | §LIN-3, §LIN-7 |
| `wkv` | source-present | §LIN-2 |
| `dsv4-hc` | source-present | §LIN-11 |
| `DRM_ACCEL` / `DRM_IOCTL_ACCEL` | source-present (driver) | linux `drivers/accel/drm_accel.c` (§DRIVER-1); canonical driver details in `drivers.md` |

**Note on `hisparse`:** searched the clones for `hisparse` as a file/symbol; no match found under that exact name. The sparse-attention functionality it likely refers to is source-present under other names (§SPARSE: lightning-indexer, fattn-sparse, flash_attn_sparse_compact, minimax_sparse_ops). Recorded as `no-snippet-found` for the literal name, `unverified` for the alias hypothesis — not invented.

### LT-1. llama.cpp CUDA FWHT (`fwht.cu`)

**Provenance:** llama-cpp @ `713fee7f` · `ggml/src/ggml-cuda/fwht.cu` L10–L69 (`fwht_cuda`, abridged) + L70 (`fwht_cuda_block`) · license MIT · language CUDA C++ · backend CUDA · status verified-source, abridged.

Fast Walsh-Hadamard transform (used in some attention/linear-attention paths). Two variants (global + block). The README long-tail name `fwht` maps here; Vulkan/OpenCL twins exist.

```cuda
__global__ void fwht_cuda(const T * src, float * dst, const int64_t n_rows, const float scale) {
    constexpr int warp_size = ggml_cuda_get_physical_warp_size();

    const int64_t r = (int64_t) blockIdx.x * blockDim.y + threadIdx.y;

    if (r >= n_rows) {
        return;
    }

    src += r * N;
    dst += r * N;

    static constexpr int el_w = N / warp_size;
    float     reg[el_w];
    const int lane = threadIdx.x;

    ggml_cuda_pdl_sync();
#pragma unroll
    for (int i = 0; i < el_w; ++i) {
        reg[i] = ggml_cuda_cast<float>(src[i * warp_size + lane]) * scale;
    }

#pragma unroll
    for (int h = 1; h < warp_size; h *= 2) {
... [abridged: truncated at 24 lines of excerpt] ...
```

**Family fields:** FWHT: Hadamard transform; CUDA/Vulkan/OpenCL.

**Annotations:**

- FWHT: Hadamard transform; two variants.
- Not checked: block variant.

### LT-2. llama.cpp CUDA snake activation (`snake.cu`)

**Provenance:** llama-cpp @ `713fee7f` · `ggml/src/ggml-cuda/snake.cu` L9–L72 (`snake_kernel`, full) · license MIT · language CUDA C++ · backend CUDA · status verified-source.

The `snake` activation (periodic + silu-style, used in some diffusion/audio models): `snake_kernel` computes the snake function elementwise. The README long-tail name `snake` maps here; Vulkan `snake.comp` is the twin.

```cuda
static __global__ void snake_kernel(
        const T     * __restrict__ x,
        const float * __restrict__ a,
        const float * __restrict__ inv_b,
        T           * __restrict__ dst,
        const int    total,
        const uint3  T_len_fastdiv) {
    const int idx = blockIdx.x * blockDim.x + threadIdx.x;
    if (idx >= total) return;

    const int c = (int) fastdiv((uint32_t) idx, T_len_fastdiv);

    const float xi = ggml_cuda_cast<float>(x[idx]);
    const float s  = sinf(a[c] * xi);
    dst[idx] = ggml_cuda_cast<T>(xi + s * s * inv_b[c]);
}

// Internal launcher with explicit x/a/inv_b/dst tensors.
// Shared by the public op (reads dst->src) and the fusion path (explicit args).
static void launch_snake(ggml_backend_cuda_context & ctx,
                         const ggml_tensor * x,
                         const ggml_tensor * a,
                         const ggml_tensor * inv_b,
                         ggml_tensor *       dst) {
... [abridged: truncated at 24 lines of excerpt] ...
```

**Family fields:** Activation: snake; elementwise.

**Annotations:**

- Snake activation elementwise.
- Vulkan twin.

### LT-3. llama.cpp CUDA softcap (`softcap.cu`)

**Provenance:** llama-cpp @ `713fee7f` · `ggml/src/ggml-cuda/softcap.cu` L3–L37 (`softcap_f32`, full) · license MIT · language CUDA C++ · backend CUDA · status verified-source.

Logit softcapping (`softcap_f32`): `dst = softcap * tanh(x / softcap)` elementwise — the Gemma-style logit softcap. The README long-tail name `softcap` maps here; it also appears as the attention template param `Is_softcap` (ATT-1).

```cuda
static __global__ void softcap_f32(const float * x, float * dst, const float scale, const float softcap, const int k) {
    ggml_cuda_pdl_lc();
    const int i = blockDim.x*blockIdx.x + threadIdx.x;

    if (i >= k) {
        return;
    }

    ggml_cuda_pdl_sync();
    dst[i] = tanhf(scale * x[i]) * softcap;
}

static void softcap_f32_cuda(const float * x, float * dst, const float scale, const float softcap, const int k, cudaStream_t stream) {
    const int num_blocks = (k + CUDA_SOFTCAP_BLOCK_SIZE - 1) / CUDA_SOFTCAP_BLOCK_SIZE;
    const ggml_cuda_kernel_launch_params launch_params = ggml_cuda_kernel_launch_params(num_blocks, CUDA_SOFTCAP_BLOCK_SIZE, 0, stream);
    ggml_cuda_kernel_launch(softcap_f32, launch_params, x, dst, scale, softcap, k);
}

// fused GGML_OP_SCALE + GGML_UNARY_OP_TANH + GGML_OP_SCALE
void ggml_cuda_op_softcap(ggml_backend_cuda_context & ctx, ggml_tensor * dst, ggml_tensor * src) {
    const ggml_tensor * src0 = src->src[0];
    const float * src0_d = (const float *)src0->data;
    float * dst_d = (float *)dst->data;
    cudaStream_t stream = ctx.stream();
... [abridged: truncated at 24 lines of excerpt] ...
```

**Family fields:** Activation: softcap; elementwise.

**Annotations:**

- Softcap: tanh-bounded scaling.
- Also an attention template param (ATT-1).

### LT-4. llama.cpp CUDA triangular solve (`solve_tri.cu`)

**Provenance:** llama-cpp @ `713fee7f` · `ggml/src/ggml-cuda/solve_tri.cu` L90–L160 (`solve_tri_f32_fast`, abridged) + L8 (`get_batch_pointers`) · license MIT · language CUDA C++ · backend CUDA · status verified-source, abridged.

Triangular solve (forward/back substitution) for batched small systems — used in some sampling/uncertainty paths. The README long-tail name `solve_tri` maps here; Metal `solve_tri.metal`/`tri.metal`, Vulkan `solve_tri.comp`, OpenCL `solve_tri.cl` are twins.

```cuda
static __global__ void solve_tri_f32_fast(const float * __restrict__ A,
                                          const float * __restrict__ B,
                                          float * __restrict__ X,
                                          const uint3  ne02,
                                          const size_t nb02,
                                          const size_t nb03,
                                          const size_t nb12,
                                          const size_t nb13,
                                          const size_t nb2,
                                          const size_t nb3,
                                          const int    n_arg,
                                          const int    k_arg) {
    const int n = n_template == 0 ? n_arg : n_template;
    const int k = k_template == 0 ? k_arg : k_template;

    const int batch_idx = blockIdx.x;
    const int lane      = threadIdx.x;
    const int col_idx   = threadIdx.y;

    if (col_idx >= k) {
        return;
    }

    const uint2   i02_i03 = fast_div_modulo(batch_idx, ne02);
... [abridged: truncated at 24 lines of excerpt] ...
```

**Family fields:** Linear algebra: triangular solve; batched.

**Annotations:**

- Triangular solve; batched.
- Metal/Vulkan/OpenCL twins.

### LT-5. llama.cpp CUDA out-product (`out-prod.cu`)

**Provenance:** llama-cpp @ `713fee7f` · `ggml/src/ggml-cuda/out-prod.cu` L5–L60 (`k_compute_out_prod_ptrs`, abridged) · license MIT · language CUDA C++ · backend CUDA · status verified-source, abridged.

Outer-product kernel (computes out-product pointers/accumulation). The README long-tail name `out-prod` maps here; Vulkan `out_prod.comp` is the twin.

```cuda
static __global__ void k_compute_out_prod_ptrs(
        const float * src0_d, const float * src1_d, float * dst_d,
        const float ** ptrs_a, const float ** ptrs_b, float ** ptrs_c,
        const int64_t ne2, const int64_t ne3,
        const int64_t dps2, const int64_t dps3,
        const size_t s02, const size_t s03,
        const size_t s12, const size_t s13,
        const size_t s2,  const size_t s3) {
    const int64_t i2 = blockIdx.x*blockDim.x + threadIdx.x;
    const int64_t i3 = blockIdx.y*blockDim.y + threadIdx.y;

    if (i2 >= ne2 || i3 >= ne3) {
        return;
    }

    const int64_t idx = i3*ne2 + i2;

    ptrs_a[idx] = src0_d + (i3/dps3)*s03 + (i2/dps2)*s02;
    ptrs_b[idx] = src1_d +  i3      *s13 +  i2      *s12;
    ptrs_c[idx] = dst_d  +  i3      *s3  +  i2      *s2;
}

void ggml_cuda_out_prod(ggml_backend_cuda_context & ctx, ggml_tensor * dst) {
    const ggml_tensor * src0 = dst->src[0];
... [abridged: truncated at 24 lines of excerpt] ...
```

**Family fields:** Outer product: CUDA/Vulkan.

**Annotations:**

- Outer product.
- Vulkan twin.

### LT-6. llama.cpp CUDA MoE weighted reduction (`moe-weighted-reduction.cu`)

**Provenance:** llama-cpp @ `713fee7f` · `ggml/src/ggml-cuda/moe-weighted-reduction.cu` L3–L65 (`moe_weighted_reduction_f32`, full) · license MIT · language CUDA C++ · backend CUDA · status verified-source.

MoE expert-combine weighted reduction: reduces expert outputs with routing weights. The README long-tail name `moe-weighted-reduction` maps here (full 65-line file shown).

```cuda
static __global__ void moe_weighted_reduction_f32(const float * __restrict__ experts,
                                                  const float * __restrict__ expert_scale,
                                                  const float * __restrict__ weights,
                                                  float * __restrict__ dst,
                                                  const int64_t n_embd,
                                                  const int     n_expert_used) {
    const int64_t token = blockIdx.x;
    const int64_t col   = (int64_t) blockIdx.y * blockDim.x + threadIdx.x;
    if (col >= n_embd) {
        return;
    }

    const uint64_t first_row   = (uint64_t) token * n_expert_used;
    const float    first_scale = expert_scale != nullptr ? expert_scale[first_row] : 1.0f;
    float          sum         = (experts[first_row * n_embd + col] * first_scale) * weights[first_row];

    for (int expert = 1; expert < n_expert_used; ++expert) {
        const uint64_t row   = first_row + expert;
        const float   scale = expert_scale != nullptr ? expert_scale[row] : 1.0f;
        sum += (experts[row * n_embd + col] * scale) * weights[row];
    }
    dst[token * n_embd + col] = sum;
}

... [abridged: truncated at 24 lines of excerpt] ...
```

**Family fields:** MoE combine: weighted reduction.

**Annotations:**

- Weighted reduction over experts.
- Full file shown.

### LT-7. llama.cpp CUDA batch-copy (`batch-copy.cu`)

**Provenance:** llama-cpp @ `713fee7f` · `ggml/src/ggml-cuda/batch-copy.cu` L14–L80 (`ggml_cuda_batch_copy_kernel`, abridged) · license MIT · language CUDA C++ · backend CUDA · status verified-source, abridged.

Batched copy: copies many small buffers described by a descriptor array in one launch (reduces launch overhead for many small copies). The README long-tail name `batch-copy` maps here.

```cuda
static __global__ void ggml_cuda_batch_copy_kernel(const ggml_cuda_batch_copy_descriptor * copies, size_t count) {
    // Blocks along y cooperate on each descriptor.
    const size_t index = blockIdx.x;
    if (index >= count) {
        return;
    }
    const size_t first = (size_t) blockIdx.y * blockDim.x + threadIdx.x;
    const size_t stride = (size_t) gridDim.y * blockDim.x;
    const auto copy = copies[index];
    // Use 16-, 8-, 4-, or 2-byte copies when both pointers meet that alignment; threads copy separate chunks.
    const uintptr_t alignment = (uintptr_t) copy.src | (uintptr_t) copy.dst;
    size_t tail = 0;
    if (alignment % 16 == 0) {
        for (size_t i = first; i < copy.size / 16; i += stride) {
            ggml_cuda_memcpy_1<16>(copy.dst + 16*i, copy.src + 16*i);
        }
        tail = copy.size / 16 * 16;
    } else if (alignment % 8 == 0) {
        for (size_t i = first; i < copy.size / 8; i += stride) {
            ggml_cuda_memcpy_1<8>(copy.dst + 8*i, copy.src + 8*i);
        }
        tail = copy.size / 8 * 8;
    } else if (alignment % 4 == 0) {
        for (size_t i = first; i < copy.size / 4; i += stride) {
... [abridged: truncated at 24 lines of excerpt] ...
```

**Family fields:** Copy: batched descriptor copy.

**Annotations:**

- Descriptor-array batched copy.
- Launch-overhead reduction pattern.

### LT-8. llama.cpp CUDA `inkling2` + `count-equal` + `cross-entropy-loss`

**Provenance:** llama-cpp @ `713fee7f` · `ggml/src/ggml-cuda/inkling2.cu`, `count-equal.cu`, `cross-entropy-loss.cu` (inventory; not excerpted — `not-checked`) · license MIT · language CUDA C++ · backend CUDA · status verified-source (files exist); bodies not excerpted.

See §LIN-12. `count-equal` (count of equal elements) supports MoE routing; `cross-entropy-loss` is the training loss kernel; `inkling2` is an Inkling2 model op. Recorded as inventory evidence.

*No code block — see notes.*

**Family fields:** Long tail: inkling2/count-equal/cross-entropy-loss.

**Annotations:**

- See §LIN-12.

### LT-9. vLLM merge-attention-states (split-KV LSE combine)

**Provenance:** vllm @ `81132543` · `csrc/attention/merge_attn_states.cu` L18–L80 (`merge_attn_states_kernel`, abridged) · license Apache-2.0 · language CUDA C++ · backend CUDA · status verified-source, abridged.

The split-KV attention combine: merges partial attention outputs (with their log-sum-exp values) from split-KV decode into a single output via LSE weighting. The flash-attention repo's `flash_fwd_combine.cu` is the analogous combine for FA. This is the `flash_attn_combine`-class kernel the README mentions.

```cuda
__global__ void merge_attn_states_kernel(
    output_t* output, float* output_lse, const scalar_t* prefix_output,
    const float* prefix_lse, const scalar_t* suffix_output,
    const float* suffix_lse, const uint num_tokens, const uint num_heads,
    const uint head_size, const uint prefix_head_stride,
    const uint output_head_stride, const uint prefix_lse_head_stride,
    const uint prefix_lse_token_stride, const uint suffix_lse_head_stride,
    const uint suffix_lse_token_stride, const uint output_lse_head_stride,
    const uint output_lse_token_stride, const uint prefix_num_tokens,
    const float* output_scale) {
  // Inputs always load 128-bit packs (pack_size elements of scalar_t).
  // Outputs store pack_size elements of output_t, which is smaller for FP8.
  using input_pack_t = uint4;
  using output_pack_t =
      std::conditional_t<USE_FP8_OUTPUT,
                         std::conditional_t<sizeof(scalar_t) == 4, uint, uint2>,
                         uint4>;
  const uint pack_size = 16 / sizeof(scalar_t);
  const uint threads_per_head = head_size / pack_size;

  const uint global_idx = blockIdx.x * NUM_THREADS + threadIdx.x;
  const uint token_head_threads = num_tokens * num_heads * threads_per_head;

  if (global_idx >= token_head_threads) return;
... [abridged: truncated at 24 lines of excerpt] ...
```

**Family fields:** Attention combine: split-KV LSE merge.

**Annotations:**

- LSE-weighted merge of split-KV partials.
- FA analogue: flash_fwd_combine.cu.
- Not checked: full body.

### LT-10. vLLM dsv3 fused A-GEMM + FP32 router GEMM

**Provenance:** vllm @ `81132543` · `csrc/dsv3_fused_a_gemm.cu`, `csrc/fp32_router_gemm.cu`, `csrc/fp32_router_gemm_entry.cu` (inventory; not excerpted — `not-checked`) · license Apache-2.0 · language CUDA C++ · backend CUDA · status verified-source (files exist); bodies not excerpted.

vLLM ships model-specific fused GEMMs: `dsv3_fused_a_gemm.cu` (DeepSeek-V3 fused A projection) and `fp32_router_gemm.cu` (FP32 router GEMM for MoE routing). Recorded as inventory evidence for the model-specific fused-GEMM pattern; the fusion is source-present in these files (bodies `not-checked`).

*No code block — see notes.*

**Family fields:** Model-specific fused GEMM: dsv3/router.

**Annotations:**

- Inventory is the evidence.
- Not checked: bodies.

### LT-11. TensorRT-LLM XQA + FMHA v2 (cubin/vendor kernels)

**Provenance:** tensorrt-llm @ `1cebe64b` · `cpp/kernels/xqa/mha.cu` L1500 (`CUBIN_EXPORT __global__ kernel_mha_impl`, inventory) + `cpp/kernels/fmha_v2/src/fused_multihead_attention.cpp` (host wrapper) + `cpp/kernels/fmha_v2/src/convert.cu` L24 (`convert_int32_to_int8_kernel`) + `cpp/include/tensorrt_llm/deep_gemm/fp8_gemm.cuh` · license NVIDIA license mix (`LICENSE`) · language CUDA C++ · backend CUDA · status verified-source (files exist); XQA kernels are precompiled cubins (`cpp/tensorrt_llm/kernels/trtllmGenKernels/fmha/lib` under NVIDIA Software License Agreement per LICENSE).

TensorRT-LLM's decode attention (XQA) and FMHA v2 are largely precompiled/vendor kernels: the XQA `mha.cu` uses `CUBIN_EXPORT` (kernels shipped as cubins under the NVIDIA software license), and the LICENSE explicitly lists `trtllmGenKernels/fmha/lib` and `internal_cutlass_kernels` under the NVIDIA Software License Agreement. The `convert.cu` type-conversion kernels are source-present. Recorded so the TensorRT-LLM row is honest about source availability: some kernels are source-present (convert, host wrappers), the core XQA/FMHA are vendor cubins (`no-snippet-found` for source).

*No code block — see notes.*

**Family fields:** Decode attention: vendor cubins (XQA/FMHA); source-present: convert kernels.

**Annotations:**

- XQA/FMHA core: vendor cubins (NVIDIA Software License Agreement).
- convert.cu type-conversion kernels: source-present.
- DeepGEMM wrappers in TRT-LLM mirror deep-gemm (§GEMM-1).

### LT-12. llama.cpp Vulkan get_rows_back (backward/scatter gather)

**Provenance:** llama-cpp @ `713fee7f` · `ggml/src/ggml-vulkan/vulkan-shaders/get_rows_back.comp` L8–L50 (`void main()`, abridged) · license MIT · language SPIR-V GLSL · backend Vulkan · status verified-source, abridged.

The README long-tail name `get_rows_back` maps to this Vulkan shader (backward/scatter variant of get_rows). See §EMB-5 for the gather family.

```c
void main() {
    const uint col = gl_GlobalInvocationID.x;

    if (col >= p.ne20) {
        return;
    }

    for (uint row = gl_GlobalInvocationID.y; row < p.ne21; row += gl_WorkGroupSize.y * gl_NumWorkGroups.y) {
        float sum = 0.0f;
        for (uint i = 0; i < p.ne10; ++i) {
            if (data_b[get_boffset() + i*p.nb10] == int(row)) {
                sum += data_a[get_aoffset() + i*p.nb01 + col*p.nb00];
            }
        }

        data_d[get_doffset() + row*p.nb21 + col*p.nb20] = sum;
    }
}
```

**Family fields:** Gather/scatter: backward variant; Vulkan.

**Annotations:**

- Backward/scatter gather variant.
- See §EMB-1/2/5.

### DRIVER-1. Linux DRM accelerator driver (`drm_accel.c`) — driver, not tensor kernel

**Provenance:** linux @ `292ac9b6` · `drivers/accel/drm_accel.c` L20–L60 (`accel_minors_xa`, `accel_sysfs_device_minor`, abridged) · license GPL-2.0 · language C (Linux kernel) · backend accelerator driver (DRM accel) · status verified-source, abridged; canonical driver details in [`drivers.md`](drivers.md).

Per README step 13, DRM_ACCEL / DRM_IOCTL_ACCEL accelerator-driver snippets (registration + dispatch + memory + fence + synchronization + capability + queue + runtime + test) are recorded as **driver** findings, not tensor-kernel findings, with canonical details in `drivers.md`. The Linux clone carries `drivers/accel/drm_accel.c` (the DRM accel subsystem core, copyright HabanaLabs) plus vendor accel drivers (`amdxdna`, `ethosu`, `habanalabs`, `ivpu`, `qaic`, `rocket`). This row records the driver-layer presence; the ioctl/dispatch/fence mechanics are canonical in `drivers.md` and not duplicated here.

```c

DEFINE_XARRAY_ALLOC(accel_minors_xa);

static const struct device_type accel_sysfs_device_minor = {
	.name = "accel_minor"
};

static char *accel_devnode(const struct device *dev, umode_t *mode)
{
	return kasprintf(GFP_KERNEL, "accel/%s", dev_name(dev));
}

static const struct class accel_class = {
	.name = "accel",
	.devnode = accel_devnode,
};

static int accel_sysfs_init(void)
{
	return class_register(&accel_class);
}

static void accel_sysfs_destroy(void)
{
... [abridged: truncated at 24 lines of excerpt] ...
```

**Family fields:** Driver: DRM accel registration/dispatch; cross-ref drivers.md.

**Annotations:**

- DRM accel subsystem core (XArray of accel minors, sysfs device type).
- Vendor accel drivers present: amdxdna, ethosu, habanalabs, ivpu, qaic, rocket.
- Canonical driver treatment: `drivers.md` (not duplicated).


## Fused kernels

**Step 14 requirement.** This section documents source-backed fused-kernel implementations and equivalent unfused chains across backends, separating **fusion in source**, **compiler fusion**, **vendor-primitive fusion**, **graph fusion**, **persistent / megakernels**, and **claimed-only fusion**. Fusion is *not* inferred from names: every "fused" claim below is backed by a kernel body that performs multiple logical ops in one launch, or is explicitly marked `no-snippet-found` / `not-checked` / `claimed-only`. No speedups are claimed (no measured evidence is presented here); the analysis describes what fusion *changes* (traffic / launches / allocations / intermediates) and *when it can hurt* (registers / spills / occupancy / serialization), grounded in source comments and findings.md where available.

**What fusion changes (general).** Fusing a chain A→B→C into one kernel: (1) removes intermediate global-memory writes+reads of A's output and B's output (the "intermediate tensor" traffic), (2) removes kernel launches and their synchronization points, (3) removes allocator round-trips for intermediates, (4) improves data locality (B consumes A's output while it is in registers/shared memory). **When fusion hurts:** (1) register pressure rises (more live values per thread) → spills to local memory → occupancy drops; (2) a fused kernel may serialize work that separate kernels would overlap; (3) a fused kernel loses the ability to use a specialized library kernel (e.g. cuBLAS/cutlass) for one stage; (4) launch-config compromises (one grid must serve all stages). The findings.md records real instances of fusion hurting: **#6** (sycl-tla XeRowBroadcast/XeColBroadcast register spills — "Reduces register spills ... to improve occupancy") and **#5** (epilogue double-rounding correctness). These are cited, not inferred.

### Fusion in source (hand-written fused kernels)

### FUSE-1. llama.cpp CUDA gate/up/GLU fusion dispatcher (`fusion.cu`)

**Provenance:** llama-cpp @ `713fee7f` · `ggml/src/ggml-cuda/fusion.cu` L26–L120 (`ggml_cuda_mm_weight_scale_fusable`, `ggml_cuda_should_fuse_mul_mat`, abridged) · license MIT · language CUDA C++ (host dispatcher) · backend CUDA · status verified-source, abridged.

This is the host-side fusion *decision* logic, and it is the honest way to document llama.cpp fusion: rather than claiming "fused" from a name, `fusion.cu` inspects the graph (are `ffn_up`/`ffn_gate` both `MUL_MAT` and `glu` a `GLU`?) and decides whether to route the triple through a fused kernel path. `ggml_cuda_mm_weight_scale_fusable` checks that weight scales are contiguous and per-expert (for MoE) before enabling fusion. The actual fused kernel is `mul_mat_q` with `fusion_available` (GEMM-2). This is **fusion in source** decided at graph-analysis time, with an unfused fallback (separate MUL_MAT + GLU kernels) when the conditions are not met.

```cuda
static bool ggml_cuda_mm_weight_scale_fusable(const ggml_tensor * mm) {
    const ggml_tensor * s = ggml_get_src_scale(mm, 0);
    return s && s->type == GGML_TYPE_F32 && ggml_is_contiguous(s) &&
        ggml_nelements(s) == (mm->op == GGML_OP_MUL_MAT_ID ? mm->src[0]->ne[2] : 1) &&
        (mm->src[0]->type == GGML_TYPE_NVFP4 || mm->src[0]->type == GGML_TYPE_F8_E4M3);
}

static bool ggml_cuda_should_fuse_mul_mat(const ggml_tensor * ffn_up,
                                          const ggml_tensor * ffn_gate,
                                          const ggml_tensor * glu,
                                          const ggml_tensor * ffn_up_bias = nullptr,
                                          const ggml_tensor * ffn_gate_bias = nullptr) {
    const bool has_bias = ffn_up_bias != nullptr || ffn_gate_bias != nullptr;

    if (has_bias && (!ffn_up_bias || !ffn_gate_bias)) {
        return false;
    }

    const bool is_mul_mat     = ffn_up->op == GGML_OP_MUL_MAT     && ffn_gate->op == GGML_OP_MUL_MAT     && glu->op == GGML_OP_GLU;
    const bool is_mul_mat_id  = ffn_up->op == GGML_OP_MUL_MAT_ID  && ffn_gate->op == GGML_OP_MUL_MAT_ID  && glu->op == GGML_OP_GLU;

    GGML_ASSERT(ffn_up && ffn_gate && glu);

    if (!is_mul_mat && !is_mul_mat_id) {
... [abridged: truncated at 24 lines of excerpt] ...
```

**Family fields:** Fusion type: source (graph-dispatched). Fuses: gate GEMM + up GEMM + GLU activation. Unfused fallback present.

**Annotations:**

- `ggml_cuda_should_fuse_mul_mat` checks op types (MUL_MAT + MUL_MAT + GLU) and bias presence — fusion is conditional, with unfused fallback.
- `ggml_cuda_mm_weight_scale_fusable` gates on scale layout (per-tensor vs per-expert) — source-present precondition.
- Unfused equivalent: separate `ggml_cuda_op_mul_mat` + GLU kernel (the fallback path).
- This is the canonical example of *not* inferring fusion from names: the dispatcher proves the fusion conditionally exists.

### FUSE-2. vLLM fused MLA+RoPE+cache (`cache_kernels_fused.cu`) — see PAGED-2

**Provenance:** vllm @ `81132543` · `csrc/cache_kernels_fused.cu` L24–L110 (excerpted as PAGED-2) · status verified-source.

Cross-reference: the fused MLA-key-concat + RoPE + cache-insert kernel is excerpted as PAGED-2. Fusion analysis: the unfused chain is `concat_and_cache_mla_kernel` (cache_kernels.cu L492) + a separate RoPE kernel; the fused kernel performs concat+RoPE+insert in one launch, removing the intermediate key-concat tensor write/read and one launch. See §MLA-2 and §PAGED-2 for the body.

*No code block — see notes.*

**Family fields:** Fusion type: source. Fuses: MLA concat + RoPE + cache insert.

**Annotations:**

- See PAGED-2, MLA-2. Fusion type: source. Removes intermediate concat tensor + one launch.

### FUSE-3. vLLM fused QK-norm+RoPE+KV-insert (`fused_qknorm_rope_kernel.cu`, `fused_deepseek_v4_qnorm_rope_kv_insert_kernel.cu`)

**Provenance:** vllm @ `81132543` · `csrc/fused_qknorm_rope_kernel.cu` L104–L185 (`fusedQKNormRopeKernel`, abridged) + L331 (`...NTokenHeads`) + `csrc/fused_deepseek_v4_qnorm_rope_kv_insert_kernel.cu` L480–L560 (MLA-2) + `csrc/fused_minimax_m3_qknorm_rope_kv_insert_kernel.cu` + `csrc/fused_muse_spark_qknorm_rope_kv_insert_*.cu` (inventory) · license Apache-2.0 · language CUDA C++ · backend CUDA · status verified-source, abridged.

A recurring vLLM fusion pattern across model families (DeepSeek-V4, MiniMax-M3, Muse-Spark): QK-norm + RoPE + KV-cache insertion (+ quantization) fused into one kernel. The fusion is source-present (kernel bodies perform norm+rope+insert), and the *family* of these files (5+ model-specific variants) is itself evidence that fusion is a deliberate, repeated engineering pattern here — not a name. The unfused equivalent chain: QK-norm kernel + `rotary_embedding_kernel` (pos_encoding_kernels.cu) + `reshape_and_cache_kernel` (cache_kernels.cu).

```cuda
__global__ void fusedQKNormRopeKernel(
    void* qkv_void,                  // Combined QKV tensor
    int const num_heads_q,           // Number of query heads
    int const num_heads_k,           // Number of key heads
    int const num_heads_v,           // Number of value heads
    float const eps,                 // Epsilon for RMS normalization
    void const* q_weight_void,       // RMSNorm weights for query
    void const* k_weight_void,       // RMSNorm weights for key
    void const* cos_sin_cache_void,  // Pre-computed cos/sin cache
    int64_t const* position_ids,     // Position IDs for RoPE
    int const num_tokens,            // Number of tokens
    int const rotary_dim             // Dimension for RoPE
) {
#if (!defined(__CUDA_ARCH__) || __CUDA_ARCH__ < 800) && !defined(USE_ROCM)
  if constexpr ((std::is_same_v<scalar_t_in, c10::BFloat16>) ||
                std::is_same_v<scalar_t_cache, c10::BFloat16>) {
    return;
  } else {
#endif

    using Converter = vllm::_typeConvert<scalar_t_in>;
    static_assert(Converter::exists,
                  "Input QKV data type is not supported for this CUDA "
                  "architecture or toolkit version.");
... [abridged: truncated at 24 lines of excerpt] ...
```

**Family fields:** Fusion type: source. Fuses: QK-norm + RoPE + KV insert (+quant). Model-family variants.

**Annotations:**

- Two kernel variants (standard L104, NTokenHeads L331) = shape-adaptive fusion.
- Model-family variants (dsv4/minimax/muse) confirm a repeated fusion pattern.
- Unfused equivalent: separate norm + RoPE + cache kernels.
- Fusion type: source.

### FUSE-4. DeepGEMM SwiGLU-epilogue GEMM (`sm100_bf16_gemm_nt_with_swiglu_n5632_k1024.cuh`)

**Provenance:** deep-gemm @ `09e7d8e7` · `deep_gemm/include/deep_gemm/experimental/sm100_bf16_gemm_nt_with_swiglu_n5632_k1024.cuh` L110–L180 (`abridged`) + `sm100_bf16_gemm_nt_with_add_norm_n1024_k1024.cuh` + `sm100_bf16_gemm_nt_with_bias_add_norm_n1024_k1024.cuh` + `sm100_bf16_gemm_nt_segmented_k256.cuh` + `sm100_newton_schulz.cuh` (inventory) · license MIT · language CUDA C++ · backend CUDA (sm100) · status verified-source, abridged.

DeepGEMM ships GEMM kernels with fused epilogues: the `with_swiglu` variant applies SwiGLU activation in the GEMM epilogue (the "GEMM + activation" fusion), `with_add_norm` / `with_bias_add_norm` fuse residual-add + norm into the epilogue, and `with_segmented` fuses segmented reduction. The epilogue operators live in `deep_gemm/include/deep_gemm/epilogue/operators.cuh` + `sm100_store_cd*.cuh`. This is **fusion in source** at the GEMM-epilogue level: the activation/norm is part of the kernel's store stage, removing the intermediate GEMM-output write+read. The `experimental/` directory naming (`with_swiglu`, `with_add_norm`) is corroborated by the kernel bodies (epilogue operator init/prefetch, GEMM-1).

```cuda
CUTLASS_GLOBAL void __launch_bounds__(kNumThreads, 1)
sm100_bf16_gemm_nt_with_swiglu_n5632_k1024_impl(uint32_t shape_m,
                                                const __grid_constant__ cute::TmaDescriptor tensor_map_a,
                                                const __grid_constant__ cute::TmaDescriptor tensor_map_b,
                                                const __grid_constant__ cute::TmaDescriptor tensor_map_b_tail,
                                                const __grid_constant__ cute::TmaDescriptor tensor_map_cd,
                                                const __grid_constant__ cute::TmaDescriptor tensor_map_cd_tail) {
#if (defined(__CUDA_ARCH__) and (__CUDA_ARCH__ >= 1000)) or defined(__CLION_IDE__)
    constexpr bool kUse1SmM64 = kNumMulticast == 1 and BLOCK_M == 64;
    constexpr bool kUse2SmM64 = kNumMulticast == 2 and BLOCK_M == 64;
    using Allocator = cute::conditional_t<kNumMulticast == 1, cute::TMEM::Allocator1Sm, cute::TMEM::Allocator2Sm>;
    using MMAOp = cute::conditional_t<kNumMulticast == 1, ptx::SM100_MMA_F16BF16_SS, ptx::SM100_MMA_F16BF16_2x1SM_SS>;
    using SharedStorage = SM100BF16GemmWithSwiGLUSharedStorage<
        kNumMulticast, BLOCK_M, BLOCK_N, kNumAStagesOverride, kNumBStagesOverride>;
    DG_STATIC_ASSERT(sizeof(SharedStorage) <= 232448, "SharedStorage exceeds SM100 per-CTA SMEM capacity");

    constexpr uint32_t BLOCK_K = 64, kShapeN = 2816, kShapeK = 1024, kNumSwizzleBytes = 128, UMMA_K = 16;
    constexpr bool kAsymAB = SharedStorage::kAsymAB;
    constexpr bool kUseCLC = kNumMulticast == 2 and BLOCK_N == 128;
    constexpr bool kMultiWaveStatic = not kUseCLC and kNumMulticast == 2 and (kAsymAB or BLOCK_N > 80) and not (BLOCK_M == 64 and BLOCK_N == 120);
    constexpr uint32_t kNumBStageRows = SharedStorage::kNumBStageRows;
    constexpr uint32_t kNumAStages = SharedStorage::kNumAStages, kNumBStages = SharedStorage::kNumBStages;
    constexpr uint32_t kNumEpilogueStages = 2;
    constexpr uint32_t kNumNonEpilogueThreads = 128, kNumEpilogueThreads = kNumThreads - kNumNonEpilogueThreads;
... [abridged: truncated at 24 lines of excerpt] ...
```

**Family fields:** Fusion type: source (GEMM epilogue). Fuses: GEMM + SwiGLU / add+norm / segmented. sm100.

**Annotations:**

- `with_swiglu` / `with_add_norm` / `with_bias_add_norm` / `with_segmented` = fused-epilogue GEMM variants.
- Epilogue operators in `epilogue/operators.cuh` + `sm100_store_cd*.cuh`.
- Fusion type: source (GEMM epilogue). Removes intermediate GEMM output traffic.
- Not checked: epilogue operator bodies.

### FUSE-5. vLLM Triton fused norms + activation + quant (`fused_pre_fc_norms.py`, `activation.py`, `fused_sigmoid_gate_mul.py`, `qkv_padded_fp8_quant.py`)

**Provenance:** vllm @ `81132543` · `vllm/kernels/triton/fused_pre_fc_norms.py` L9–L47 (NORM-5) + `activation.py` L1–L60 (ACT-2, `_gelu_and_mul_sparse_kernel`) + `fused_sigmoid_gate_mul.py` L11–L42 (ACT-4) + `qkv_padded_fp8_quant.py` L1–L60 (QMM-8) · license Apache-2.0 · language Triton Python · backend Triton · status verified-source, abridged.

vLLM's Triton fusion set: `_gelu_and_mul_sparse_kernel` (activation.py) fuses GELU + multiply *and* an inline mean/variance normalization of the gate (the TODO comment at the load site — "Investigate delaying this load to reduce spills for large reductions" — is source-present evidence of the register-pressure cost of fusion). `fused_pre_fc_norms.py` fuses pre-FC norms; `fused_sigmoid_gate_mul.py` fuses sigmoid-gate-mul; `qkv_padded_fp8_quant.py` fuses QKV FP8 quantization with padding. These are **fusion in source** (Triton), and the activation.py TODO comment is a rare source-present acknowledgment that fusion raises register pressure/spills.

```python
# SPDX-License-Identifier: Apache-2.0
# SPDX-FileCopyrightText: Copyright contributors to the vLLM project

import torch
from torch import Tensor
from torch.library import triton_op, wrap_triton

from vllm import ir
from vllm.platforms import current_platform
from vllm.triton_utils import HAS_TRITON, tl, triton

_MAX_INTERMEDIATE_SIZE = 32768
_SUPPORTED_DTYPES = {torch.float16, torch.bfloat16, torch.float32}


@triton.jit
def _gelu_and_mul_sparse_kernel(
    x_ptr,
    output_ptr,
    d: tl.constexpr,
    std_multiplier,
    BLOCK_SIZE: tl.constexpr,
):
    row = tl.program_id(0).to(tl.int64)
... [abridged: truncated at 24 lines of excerpt] ...
```

**Family fields:** Fusion type: source (Triton). Fuses: GELU+mul+norm, pre-FC norms, sigmoid-gate-mul, QKV FP8 quant.

**Annotations:**

- `_gelu_and_mul_sparse_kernel` fuses GELU+mul+inline-norm; TODO comment acknowledges spill risk (source-present fusion cost).
- Four fused Triton kernels in `vllm/kernels/triton/`.
- Fusion type: source (Triton).
- The spill TODO is evidence for "when fusion hurts" (registers), cited not inferred.

### FUSE-6. sycl-tla Xe epilogue fusion visitor (`xe_visitor.hpp`) — fusion hurting occupancy (findings #6)

**Provenance:** sycl-tla @ `6274f15d` · `include/cutlass/epilogue/fusion/xe_visitor.hpp` (inventory; findings.md #6) + `include/cutlass/epilogue/collective/xe_epilogue.hpp` (findings.md #5) · license BSD-3-Clause · language SYCL C++ · backend SYCL (Intel Xe) · status verified-source (files exist); body not excerpted (header).

The CUTLASS epilogue-fusion visitor pattern (bias/activation/residual fused into the GEMM epilogue) is ported to SYCL in sycl-tla. findings.md records two real fusion-cost events here: **#6** "Fix register spills in XeRowBroadcast/XeColBroadcast by removing full..." — "Reduces register spills ... to improve occupancy" (fusion raising register pressure → spills → occupancy loss), and **#5** "xe_epilogue: fix identity fast path double-rounding and add EpilogueTile divisibility guard" (fusion introducing a numeric correctness issue). These are cited from findings.md (commit-backed), not inferred. This is the strongest source-tracked evidence in the clone set that fusion can hurt.

*No code block — see notes.*

**Family fields:** Fusion type: source (epilogue visitor). Documented cost: spills (findings #6), rounding (findings #5).

**Annotations:**

- findings.md #6: register spills in XeRowBroadcast/XeColBroadcast (fusion → occupancy loss).
- findings.md #5: epilogue double-rounding (fusion → correctness).
- Fusion type: source (epilogue visitor), with documented cost.
- Not checked: visitor body.

### FUSE-7. Ascend ACLNN fused add+RMSNorm+quant (vendor-primitive fusion) — see NORM-9

**Provenance:** ascend-pytorch @ `4e0f0de2` · `fxrt/fxrt/src/ops/ascend/aclnn/aclnn_add_rms_norm_quant_v2.cpp` L90–L140 (NORM-9) + `aclnn_fused_infer_attention_score.cpp` + `aclnn_ascend_quant_v3.cpp` + `aclnn_contiguous.cpp` (inventory) · license Apache-2.0-style · language C++ (ACLNN wrapper) · backend NPU/Ascend (CANN) · status verified-source (wrapper); underlying kernel is vendor binary.

The Ascend backend exposes vendor-fused ops (`aclnnAddRmsNormQuantV2` = add+RMSNorm+quantize; `aclnnFusedInferAttentionScore` = fused attention) through C++ wrappers. This is **vendor-primitive fusion**: the fusion happens inside the CANN/ACLNN library (binary), not in source-visible kernel code. The wrapper source documents the fused op's interface (parameter order, optional tensors), which is source-present evidence that the fused primitive exists, but the kernel body is `not-checked` (vendor binary). Per README, this is recorded as vendor-primitive fusion, not source fusion.

```cpp
      (*outputTuple)[kXOutIdx]->ToTensor(),
      nullptr);

  return SUCCESS;
}

OpsErrorCode AclnnAddRmsNormQuantV2::Launch(
    const std::vector<const ir::Value*>& input,
    void* workspace,
    size_t workspaceSize,
    ir::Value* output,
    void* stream) {
  auto& outputTuple = output->ToTuple();

  // Parameter order must match CalcWorkspace and ACLNN aclnnAddRmsNormQuantV2 interface
  executor_->Launch(
      workspace,
      workspaceSize,
      stream,
      input[kX1Idx]->ToTensor(),
      input[kX2Idx]->ToTensor(),
      input[kGammaIdx]->ToTensor(),
      input[kScales1Idx]->ToTensor(),
      // Optional parameters order: scales2, zeroPoints1, zeroPoints2, beta
... [abridged: truncated at 24 lines of excerpt] ...
```

**Family fields:** Fusion type: vendor-primitive. Fuses: add+RMSNorm+quant, fused attention. NPU.

**Annotations:**

- Vendor-primitive fusion: fusion inside CANN/ACLNN binary.
- Wrapper source documents fused-op interface (source-present).
- Kernel body: vendor binary, `not-checked`.
- See NORM-9.

### FUSE-8. Megakernels — persistent megakernel fusion (Hazy Research)

**Provenance:** megakernels @ `7309cec8` · `demos/low-latency-llama/rms_matvec_rope_append.cu` L10–L90 (`rms_qkv_rope_append` struct, abridged) + `upgate.cu` + `matvec_adds.cu` + `attention_partial.cu` + `attention_reduction.cu` + `rms_lm_head.cu` + `llama.cu` (the persistent megakernel driver) + `matvec_pipeline.cuh` · license MIT · language CUDA C++ (ThunderKittens-based) · backend CUDA · status verified-source, abridged.

The megakernels repo (Hazy Research, built on ThunderKittens) is the clearest example of **persistent / megakernel** fusion: a single persistent kernel that runs an entire LLM layer (or more) by chaining operations through a software pipeline. `rms_matvec_rope_append.cu` fuses RMSNorm + matvec + RoPE + KV-append into one megakernel stage (`struct rms_qkv_rope_append` with TK `rv_fl`/`sv_fl` tiles); `upgate.cu` fuses the gate/up projection; `matvec_adds.cu` fuses matvec + residual adds; `llama.cu` is the driver that sequences the whole model. This is fusion by *construction* (one persistent kernel, many logical ops), and the TK tile primitives (`kittens::rv_fl<16>`, `matvec_reduce`) make the fusion explicit in source. The megakernel approach trades occupancy/registers for eliminated launch overhead and intermediate traffic — the classic fusion tradeoff, here a deliberate architecture.

```cuda
template <typename Config, typename Globals> struct rms_qkv_rope_append {
    static constexpr int opcode =
        OPCODE_RMS_QKV_MatVecRopeAppend; // Op index within the layer --
                                         // controls which barrier to listen to.

    static constexpr int K_BLK_START = 2048 / Globals::matvec_block_size;
    static constexpr int V_BLK_START = 2560 / Globals::matvec_block_size;
    static constexpr int EXPECTED_ARRIVAL_COUNT = 512;

    using rope_t = kittens::sv_fl<Globals::head_dim>;

    __device__ static inline uint8_t *get_rope_cos_ptr(megakernel::state<Config> &s) {
        return (uint8_t *)s.scratch() + Config::SCRATCH_BYTES - 512;
    }
    __device__ static inline uint8_t *get_rope_sin_ptr(megakernel::state<Config> &s) {
        return (uint8_t *)s.scratch() + Config::SCRATCH_BYTES - 256;
    }
    __device__ static inline rope_t &get_rope_cos(megakernel::state<Config> &s) {
        return *reinterpret_cast<rope_t *>(get_rope_cos_ptr(s));
    }
    __device__ static inline rope_t &get_rope_sin(megakernel::state<Config> &s) {
        return *reinterpret_cast<rope_t *>(get_rope_sin_ptr(s));
    }

... [abridged: truncated at 24 lines of excerpt] ...
```

**Family fields:** Fusion type: persistent/megakernel. Fuses: whole-layer (norm+matvec+rope+append+gate/up+adds).

**Annotations:**

- `struct rms_qkv_rope_append`: RMSNorm+matvec+RoPE+append in one TK tile pipeline.
- Persistent megakernel architecture (llama.cu driver sequences the model).
- Fusion type: persistent/megakernel. Eliminates launches + intermediates by construction.
- TK tile primitives make fusion source-visible.

### FUSE-9. SGLang Triton fused MoE (`fused_moe_triton_kernels.py`) — see MOE-5

**Provenance:** sglang @ `be59d565` · `python/sglang/kernels/ops/moe/fused_moe_triton_kernels.py` L313–L420 (MOE-5) · license Apache-2.0 · language Triton Python · backend Triton · status verified-source; see MOE-5.

Cross-reference: the SGLang fused MoE kernel (MOE-5) fuses routed-expert GEMM + activation (+ gate/up split in the `A_OUTPUT_SLICES == 2` path) in one Triton kernel. Fusion type: source (Triton). The GPTQ/AWQ variant adds in-kernel weight dequantization (quantize+GEMM fusion).

*No code block — see notes.*

**Family fields:** Fusion type: source (Triton). See MOE-5.

**Annotations:**

- See MOE-5. Fusion type: source (Triton). Fuses: MoE GEMM + activation (+gate/up split, +dequant).

### FUSE-10. Compiler fusion (XLA / torch.compile / Triton compiler) — not source kernels

**Provenance:** jax @ `64c594ab` (XLA fusion — compiler, no hand-written fused kernel in source); pytorch @ `80de7d11` (torch.compile / Inductor / Triton codegen — compiler); triton @ `a75aa4e5` (Triton compiler fuses `tl` ops); mindspore @ `16873579` (graph-kernel fusion expander — `ccsrc/backend/common/graph_kernel/adapter/expander.cc`, host-side planner).

**Compiler fusion** is recorded honestly as a category but has no hand-written fused kernel in source: XLA (JAX), torch.compile/Inductor (PyTorch), and the Triton compiler fuse op graphs at compile time. The fusion decisions live in compiler passes, not in kernel source. MindSpore's graph-kernel fusion expander (`expander.cc`, `graph_kernel_cluster_cloud.cc`) is a host-side fusion *planner* (source-present as a planner, not a kernel). Per README, compiler fusion is distinguished from source fusion; no fused-kernel speedup is claimed (these are compiler behaviors, version-dependent, and `not-checked` for emitted code). Recorded so the category is not silently omitted.

*No code block — see notes.*

**Family fields:** Fusion type: compiler (XLA/Inductor/Triton). No source kernel; version-dependent.

**Annotations:**

- XLA/torch.compile/Triton compiler: fusion at compile time, no source kernel.
- MindSpore graph-kernel fusion expander: host-side fusion planner (source-present).
- Fusion type: compiler. Emitted code `not-checked`.

### FUSE-11. Graph fusion (TensorRT-LLM / DirectML / CUDA graphs) — runtime graph capture

**Provenance:** tensorrt-llm @ `1cebe64b` (graph/engine fusion — runtime, version-dependent); directml @ `8700779f` (DML graph metacommands — `DxDispatch/src/dxdispatch/DirectMLHelpers/DmlGraphDeserialization.h`, host-side); pytorch @ `80de7d11` (`aten/src/ATen/cuda/CUDAGraph.cpp` — graph capture, findings.md records CUDA-graph-tree + allocator-capture fixes); sglang @ `be59d565` (`srt/layers/attention/graph_utils.py`, `graph_variants.py` — graph capture for attention).

**Graph fusion** is runtime graph capture/optimization, not a hand-written kernel: TensorRT-LLM builds fused engines, DirectML deserializes graph metacommands, PyTorch CUDA graphs capture and replay kernel sequences (findings.md records the graph-tree and allocator-capture fixes as real engineering), and SGLang captures attention graphs. Per README, graph fusion is distinguished from source fusion; the fusion happens in the runtime/compiler graph, version-dependent, `not-checked` for emitted kernels. Recorded for category completeness.

*No code block — see notes.*

**Family fields:** Fusion type: graph (runtime capture). Version-dependent; not source kernels.

**Annotations:**

- TRT-LLM/DirectML/CUDA-graphs/SGLang: runtime graph capture.
- findings.md records PyTorch CUDA-graph-tree + allocator-capture fixes.
- Fusion type: graph (runtime). Emitted kernels `not-checked`.

### FUSE-12. Claimed-only fusion (no source / no test / no benchmark in clones)

**Provenance:** various — "fused" op names in vendor libraries (cuDNN fused attention, MIOpen, oneDNN post-ops, ACLNN) where the kernel is binary; marketing/upstream claims of fusion without source in the clones; `no-snippet-found` rows throughout this atlas.

Per README step 14, claimed-only fusion is recorded explicitly: where a "fused" op exists only as a vendor binary (cuDNN/MIOpen/oneDNN/ACLNN/MPS) or as an upstream claim without source in the clones, it is marked `claimed-only` / `no-snippet-found` / `not-checked` rather than treated as source-verified. Examples in this atlas: vendor-primitive fusion (FUSE-7, ACLNN), compiler fusion (FUSE-10), graph fusion (FUSE-11), and the `no-snippet-found` rows for DirectML/Ascend/PyTorch-fused-Adam kernel source. No benchmark or speedup is claimed for any fusion (no measured evidence is presented); correctness-vs-unfused is `not-checked` for all vendor/compiler/graph fusion because the emitted kernels are not in source.

*No code block — see notes.*

**Family fields:** Fusion type: claimed-only / vendor / compiler / graph. Status recorded honestly.

**Annotations:**

- Claimed-only fusion recorded explicitly per README.
- No speedup claimed anywhere (no measured evidence in this atlas).
- Correctness-vs-unfused `not-checked` for vendor/compiler/graph fusion.


### Fused-vs-unfused: what changes, when it hurts

| Fusion | Type | Fuses | Removes | Adds / risks | Source evidence | When it hurts |
|---|---|---|---|---|---|---|
| llama.cpp gate/up/GLU (FUSE-1) | source (graph-dispatched) | gate GEMM + up GEMM + GLU | intermediate gate/up tensors, 1–2 launches | register pressure, lost cuBLAS path | `fusion.cu` dispatcher (conditional, unfused fallback) | spills if fused kernel register-heavy |
| vLLM MLA+RoPE+cache (FUSE-2/PAGED-2) | source | MLA concat + RoPE + insert | intermediate concat tensor, 1 launch | — | `cache_kernels_fused.cu` body | — |
| vLLM QK-norm+RoPE+KV (FUSE-3) | source | QK-norm + RoPE + insert (+quant) | intermediate norm/rope tensors, 1–2 launches | register pressure | `fused_*_qknorm_rope_*.cu` bodies | spills at large head-dim |
| DeepGEMM SwiGLU epilogue (FUSE-4) | source (GEMM epilogue) | GEMM + SwiGLU / add+norm | intermediate GEMM output | epilogue register pressure | `sm100_*_with_swiglu/with_add_norm` variants | epilogue occupancy |
| vLLM Triton fusions (FUSE-5) | source (Triton) | GELU+mul+norm, norms, quant | intermediates, launches | **spills (source TODO comment)** | `activation.py` TODO | spills for large reductions |
| sycl-tla Xe epilogue (FUSE-6) | source (epilogue visitor) | bias/act/residual in epilogue | intermediate epilogue tensors | **register spills (findings #6)**, rounding (#5) | findings.md #5/#6 | occupancy loss (documented) |
| Ascend ACLNN (FUSE-7) | vendor-primitive | add+RMSNorm+quant, attention | intermediates | opaque (binary) | wrapper source | not-checked |
| Megakernels (FUSE-8) | persistent/megakernel | whole-layer chain | all intermediates + launches | register/occupancy, serialization | `rms_matvec_rope_append.cu` etc. | occupancy, serialization |
| SGLang fused MoE (FUSE-9) | source (Triton) | MoE GEMM+act(+dequant) | intermediates, launches | register pressure | `fused_moe_triton_kernels.py` | spills |
| XLA/Inductor/Triton compiler (FUSE-10) | compiler | op graphs | intermediates, launches | version-dependent | compiler passes (not source) | not-checked |
| TRT-LLM/DML/CUDA-graphs (FUSE-11) | graph (runtime) | kernel sequences | launch overhead | capture complexity | runtime graph | not-checked |

**Numeric / correctness notes.** Fusion changes accumulation order and rounding: the vLLM Triton GELU kernel explicitly matches "input-dtype rounding at each native PyTorch op boundary" (source comment, FUSE-5) — evidence that fusion authors track rounding. The sycl-tla epilogue double-rounding fix (findings #5) is a source-tracked fusion-introduced correctness issue. Online softmax (attention) and RoPE inside fused kernels change the order of max/exp/normalize and rotation; correctness-vs-unfused is `not-checked` for all vendor/compiler/graph fusion (emitted kernels not in source). No nondeterminism claim is made; RNG/dropout fusion is `not-checked`.


## Cross-backend comparison

Per README step 13: a sortable/filterable kernel-family × backend coverage table (source-present vs no-snippet-found vs not-checked), plus a per-backend comparison of syntax/abstraction/launch/dispatch/build/runtime/layout/dtype/numeric/tile/memory/sync/tensor-core/version. **Backends are not ranked and no speedups are inferred** — the tables describe structure and source availability only. The canonical kernel-family × backend master table lives in [`kernels.md`](kernels.md); the table below is the *snippet-coverage* view (what this atlas actually excerpted or verified), which is a different question from "does a kernel exist".

### Snippet-coverage: kernel family × backend (this atlas)

Legend: **S** = source-present snippet excerpted in this atlas (section ref); **s** = source-present, inventory-only / not excerpted (`not-checked` body); **—** = no-snippet-found in clones; **v** = vendor-primitive delegation (no source kernel); **c** = compiler/graph fusion only.

| Kernel family | CUDA | ROCm / HIP | SYCL | Triton | Metal / MPS | DirectML | WebGPU | Vulkan | OpenCL | CPU / AMX | TPU / XLA | NPU / CANN | MUSA |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| Dense GEMM | S (GEMM-1..4) | S (GEMM-9,10) | S (GEMM-7,8) | S (GEMM-5,6) | S (GEMM-11) | v | S (GEMM-12) | S (GEMM-13) | S (GEMM-14) | S (GEMM-15) | S (GEMM-16) | v | v |
| Quantized matvec/GEMM | S (QMM-1) | S (QMM-9→GEMM-9) | S (QMM-2) | S (QMM-8) | S (QMM-3) | v | S (QMM-4) | S (QMM-5) | S (QMM-6) | S (GEMM-15) | — | v | v |
| Grouped / MoE GEMM | S (MOE-1,4,7,8,10) | S (MOE-7) | S (MOE-3) | S (MOE-5,6) | s | v | s (mul_mat_id.wgsl) | s (count_experts) | S (MOE-9) | — | S (MOE-14→GEMM-17) | v | v |
| Flash / prefill attention | S (ATT-1..4,6,7) | S (ATT-6) | S (ATT-5) | S (ATT-7) | S (ATT-10) | v | S (ATT-10) | S (ATT-10,DEC-4) | S (ATT-10,DEC-5) | — | S (ATT-8) | v | v |
| Decode attention | S (DEC-1,4,5,6) | S (DEC-1) | s | s | S (DEC-6) | v | S (DEC-3) | S (DEC-4) | S (DEC-5) | — | S (PAGED-3) | v | v |
| Paged / KV-cache attention | S (PAGED-1,2) | s | s | s | s | v | s (get_rows) | s (get_rows) | s (get_rows) | s | S (PAGED-3) | v | v |
| MLA | S (MLA-1..4) | s | — | S (MLA-3) | — | — | — | — | — | — | — | — | — |
| Sliding-window / sparse | S (SPARSE-1..5) | s | S (SPARSE-2) | S (SPARSE-5) | — | — | s | S (SPARSE-3) | — | — | — | — | — |
| RoPE | S (ROPE-1,8) | s (hipified rope.cu) | S (ROPE-2) | S (ROPE-6,7) | S (ROPE-4,5) | v | S (ROPE-3) | S (ROPE-9) | S (ROPE-9) | — | — | v | — |
| RMSNorm / LayerNorm | S (NORM-1,3,4,5) | s | S (NORM-2) | S (NORM-4,5) | S (NORM-7) | v | S (NORM-6) | S (NORM-10) | S (NORM-10) | s (oneDNN) | c (XLA) | v (NORM-9) | — |
| GeGLU / SiLU / GLU | S (ACT-1,2) | s | s | S (ACT-3,4) | s | v | s (glu.wgsl) | s | s | s | c | v | — |
| Softmax | S (SM-1,2) | s | S (SM-4) | S (SM-3) | S (SM-5) | v | S (SM-5) | S (SM-5) | S (SM-5) | s | c | v | — |
| Embedding / gather | S (EMB-1..4) | s | s | S (EMB-4) | s | v | S (EMB-5) | S (EMB-5,LT-12) | S (EMB-5) | s | s | v | — |
| Top-k / sampling | S (TOPK-1..3,6) | s | s | S (TOPK-4) | s | v | S (TOPK-5) | s | s | s | — | — | — |
| Linear-attn / GDN / SSM / WKV / GLA | S (LIN-1..3,10,11) | S (LIN-10) | S (LIN-4) | S (LIN-8,9) | S (LIN-5,6) | — | S (LIN-5) | S (LIN-5) | S (LIN-5) | — | c (Mamba XLA) | v | — |
| Quantize / dequant / cast | S (QUANT-1..4) | s | s | S (QMM-8) | S (QUANT-5) | v | s (quantize_q8) | S (QUANT-3) | S (QUANT-4) | s (repack) | c | v | — |
| Elementwise / reductions / scans | S (EW-1..3) | s | s | S (EW-3) | s | v | S (EW-4) | S (EW-5) | S (EW-5) | s | c | v | — |
| Collectives | S (COLL-1,3,4,5) | S (COLL-2) | v (oneCCL) | s (distributed.py) | — | — | — | — | — | s (Gloo/MPI) | c (XLA) | v (HCCL) | — |
| Optimizer step | S (OPT-1,2) | s | S (OPT-1) | — | v (MPS) | — | — | S (OPT-1) | — | S (OPT-2) | c | v (LAMB/Lion) | — |
| Convolution / pooling / im2col | S (CONV-1) | v (MIOpen/CK) | s | — | v (MPS) | v | s (conv2d.wgsl) | s | s | s (oneDNN) | c (XLA) | v | — |
| Long tail (fwht/snake/softcap/...) | S (LT-1..8) | s | s | — | s | — | s | s | s | — | — | — | — |

**Reading the table.** A cell marked **S** has at least one snippet excerpted in this atlas (section ref given). **s** means source files exist (verified by inventory) but the body was not excerpted here (`not-checked`). **v** means the operation is delegated to a vendor runtime (cuBLAS/cuDLNN/MIOpen/oneDNN/ACLNN/DirectML.dll/MPS) — no hand-written kernel source in the clone. **c** means compiler/graph fusion only (XLA/Inductor/Triton compiler/runtime graph), no source kernel. **—** means no-snippet-found in the clones for that family × backend. This is *coverage of this atlas*, not a claim that a backend lacks the operation (vendor delegation may implement it in binary).

### Per-backend structural comparison

| Dimension | CUDA | ROCm / HIP | SYCL | Triton | Metal | WebGPU | Vulkan | OpenCL | CPU/AMX | TPU | NPU |
|---|---|---|---|---|---|---|---|---|---|---|---|
| Syntax | CUDA C++ + CUTLASS/CuTe | HIP (hipified CUDA) / CK | SYCL C++ / dpct / CuTe-for-SYCL | Python DSL (`tl.*`) | Metal Shading Language | WGSL | SPIR-V GLSL | OpenCL C | C++ intrinsics (AMX) | Python (Pallas/Mosaic) | C++ (ACLNN wrapper) / Ascend C |
| Abstraction level | lowest (intrinsics, mma.sync/wgmma/tcgen05) | low (MFMA/WMMA intrinsics) | low-mid (dpct, SYCL primitives) | high (block-level `tl.dot`) | mid (simdgroup, threadgroup) | mid (workgroup, storage buffers) | mid (specialization constants) | mid | low (AMX tile intrinsics) | high (tile refs, `pl.dot`) | highest (op-level ACLNN) |
| Launch | `<<<grid,block,smem>>>` / graphs | hipLaunch / graphs | `parallel_for(nd_range)` / graphs | `kernel[grid] (...)` | `MTLComputeCommandEncoder` | `writeBuffer`+dispatch | `vkCmdDispatch` | `clEnqueueNDRangeKernel` | OpenMP/threads | `pl.pallas_call` | aclnn launch |
| Dispatch | runtime arch checks / templates | arch-gated stubs | dpct lowering | autotune configs | MTLDevice features | pipeline caching | specialization constants | device queries | CPUID/ISD | XLA shape | ACLNN shape |
| Build | nvcc / cutlass headers | hipcc / CK submodule | DPC++/ICX | Triton JIT (PTX/GCNA) | Xcode/Metal | browser JIT | glslc/SPIR-V | OpenCL JIT | g++/intrinsics | XLA/Mosaic JIT | CANN build |
| Tensor core | mma.sync (sm80), wgmma (sm90), tcgen05 (sm100) | MFMA (CDNA), WMMA (RDNA3) | DPAS (Intel Xe) | `tl.dot` → vendor MMA | simdgroup matrix | subgroup matrix (vendor) | subgroup matrix (vendor) | DP4A / coopmat | AMX tiles | MXU | AI core (ACLNN) |
| Memory hierarchy | global→smem→registers/TMEM | global→LDS→registers | global→slm→registers | global→smem→registers (block) | device→threadgroup→thread | storage→workgroup@ | device→workgroup@ | global→local→private | global→L1/L2→AMX tile | HBM→VMEM→SMEM | HBM→AI core |
| Sync | mbarrier, `__syncthreads`, clusters | LDS barrier, wavefront | SYCL group barrier / named barrier (findings #4) | `tl.debug_barrier` | threadgroup barrier | workgroup barrier | subgroup barrier | workgroup barrier | OpenMP | compiler-managed | ACLNN stream |
| Numeric | FP32 acc; TF32/BF16/FP8/FP4 | FP32 acc; BF16/FP8 | FP32 acc; BF16/FP8 | FP32 acc; MX formats | FP32/FP16 acc | f32 acc | float acc | FP32/DP4A int | FP32/BF16 (AMX) | FP32 acc | FP32/BF16/INT8 |
| Version sensitivity | high (arch-specific kernels) | high (CDNA/RDNA gating) | medium (ICX version; findings #4 named barrier needs IGC>=2.36) | medium (Triton release drift) | medium (OS/GPU) | low-medium | medium | medium | medium (AMX availability) | medium | high (CANN version) |

**Not compared (no measured evidence):** speed, occupancy, achieved bandwidth/FLOPS. Per README, no backend is ranked and no speedup is inferred. Structural differences above are source-present; performance differences would require measured benchmarks (none presented here).

### Gaps, unsupported, missing, not-checked

- **DirectML:** no hand-written tensor kernel source in the clone (vendor `DirectML.dll` metacommands); `no-snippet-found` for kernel source. DxDispatch dispatch layer is source-present (host-side).
- **Ascend / CANN:** vendor-primitive delegation (ACLNN/ATB); wrapper source present, kernel binary `not-checked`.
- **WebGPU collectives:** no-snippet-found (no collective device code in clones).
- **MUSA:** vendor wrapper (`ggml-musa/mudnn.cu` wraps `musa::dnn`); no hand-written kernel source beyond the wrapper.
- **Hexagon / Ethos-U / zDNN:** vendor SNPE/QNN/ZDNN wrappers; no hand-written kernel source in clones.
- **Triton associative scan:** Triton language supports scans; `no-snippet-found` for a dedicated `associative_scan` kernel file in `triton_kernels` (the `reduce.py` path covers reductions; a standalone scan kernel was not located — `not-checked`).
- **`hisparse`:** no-snippet-found under that literal name (see long-tail table); sparse functionality present under other names.
- **`RMS_NORM_MUL` / `RMS_NORM_MUL_ROPE`:** no-snippet-found as exact ggml op-name strings; the fused norm+mul is implemented (WebGPU `rms_norm_mul.wgsl`); op-name mapping `unverified`.
- **PyTorch fused Adam (FusedAdam/FusedLion/FusedLamb):** in Apex/TransformerEngine, not in the pytorch clone; `no-snippet-found` for kernel source here.
- **TensorRT-LLM XQA/FMHA core:** vendor cubins (NVIDIA Software License Agreement); `no-snippet-found` for source; convert kernels source-present.
- **TFLite CL / OpenCL (tensorflow):** kernels catalogued in `kernels.md` but not excerpted in this atlas (`not-checked`); TFLite CL has no collectives.
- **transformers / diffusers / mlc-llm / tgi / mindspore / sycl-compiler:** Python-level or compiler/vendor only; no hand-written tensor kernel source in clones (`no-snippet-found` / noted per family).

## Open questions

1. **FA4 CuTe-DSL body** (`flash_attn/cute/flash_fwd_sm100.py` etc.): recorded as inventory only; the tcgen05/TMA instruction sequence in the DSL is `not-checked`. Would change the attention-family completeness assessment if excerpted.
2. **sycl-tla Xe epilogue visitor body** (FUSE-6): findings.md #6 documents register spills; the visitor body itself is `not-checked`. Excerpting it would ground the "fusion hurts occupancy" claim in code rather than findings alone.
3. **DeepGEMM mainloop** (GEMM-1): the config block is excerpted; the TMA-load + MMA-issue mainloop (file L231+) is `not-checked`.
4. **vLLM MLA device kernel** (MLA-1): host launcher excerpted; the CUTLASS MLA collective in `cutlass_sm100_mla/` is `not-checked`.
5. **`hisparse`**: literal name not found; if it is an upstream-only or renamed kernel, locating it would close the long-tail gap.
6. **Cross-backend numeric equivalence:** RoPE/softmax/attention online-softmax semantics are claimed equivalent across backends by structure, but no measured numeric-tolerance comparison is presented (would require running the kernels; out of scope for a source atlas).
7. **Fusion correctness-vs-unfused:** `not-checked` for all vendor/compiler/graph fusion (emitted kernels not in source); source fusion (FUSE-1..5,8,9) has source-visible bodies but no test/benchmark was run here.
8. **Performance:** no speedup, occupancy, or bandwidth claim is made anywhere; all such claims would require measured evidence (none presented).
{% endraw %}
