# Cross-backend comparison [#](#cross-backend-comparison)
Per README step 13: a sortable/filterable kernel-family × backend coverage table (source-present vs no-snippet-found vs not-checked), plus a per-backend comparison of syntax/abstraction/launch/dispatch/build/runtime/layout/dtype/numeric/tile/memory/sync/tensor-core/version. **Backends are not ranked and no speedups are inferred** — the tables describe structure and source availability only. The canonical kernel-family × backend master table lives in [`kernels.md`](docs/kernels.html); the table below is the *snippet-coverage* view (what this atlas actually excerpted or verified), which is a different question from "does a kernel exist".

<a id="snippet-coverage-kernel-family--backend-this-atlas"></a>
## Snippet-coverage: kernel family × backend (this atlas) [#](#snippet-coverage-kernel-family--backend-this-atlas)
Legend: **S** = source-present snippet excerpted in this atlas (section ref); **s** = source-present, inventory-only / not excerpted (`not-checked` body); **—** = no-snippet-found in clones; **v** = vendor-primitive delegation (no source kernel); **c** = compiler/graph fusion only.

<div class="tablewrap">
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
</div>
**Reading the table.** A cell marked **S** has at least one snippet excerpted in this atlas (section ref given). **s** means source files exist (verified by inventory) but the body was not excerpted here (`not-checked`). **v** means the operation is delegated to a vendor runtime (cuBLAS/cuDLNN/MIOpen/oneDNN/ACLNN/DirectML.dll/MPS) — no hand-written kernel source in the clone. **c** means compiler/graph fusion only (XLA/Inductor/Triton compiler/runtime graph), no source kernel. **—** means no-snippet-found in the clones for that family × backend. This is *coverage of this atlas*, not a claim that a backend lacks the operation (vendor delegation may implement it in binary).

<a id="per-backend-structural-comparison"></a>
## Per-backend structural comparison [#](#per-backend-structural-comparison)
<div class="tablewrap">
| Dimension | CUDA | ROCm / HIP | SYCL | Triton | Metal | WebGPU | Vulkan | OpenCL | CPU/AMX | TPU | NPU |
|---|---|---|---|---|---|---|---|---|---|---|---|
| Syntax | CUDA C++ + CUTLASS/CuTe | HIP (hipified CUDA) / CK | SYCL C++ / dpct / CuTe-for-SYCL | Python DSL (tl.*) | Metal Shading Language | WGSL | SPIR-V GLSL | OpenCL C | C++ intrinsics (AMX) | Python (Pallas/Mosaic) | C++ (ACLNN wrapper) / Ascend C |
| Abstraction level | lowest (intrinsics, mma.sync/wgmma/tcgen05) | low (MFMA/WMMA intrinsics) | low-mid (dpct, SYCL primitives) | high (block-level tl.dot) | mid (simdgroup, threadgroup) | mid (workgroup, storage buffers) | mid (specialization constants) | mid | low (AMX tile intrinsics) | high (tile refs, pl.dot) | highest (op-level ACLNN) |
| Launch | <<<grid,block,smem>>> / graphs | hipLaunch / graphs | parallel_for(nd_range) / graphs | kernel[grid] (...) | MTLComputeCommandEncoder | writeBuffer+dispatch | vkCmdDispatch | clEnqueueNDRangeKernel | OpenMP/threads | pl.pallas_call | aclnn launch |
| Dispatch | runtime arch checks / templates | arch-gated stubs | dpct lowering | autotune configs | MTLDevice features | pipeline caching | specialization constants | device queries | CPUID/ISD | XLA shape | ACLNN shape |
| Build | nvcc / cutlass headers | hipcc / CK submodule | DPC++/ICX | Triton JIT (PTX/GCNA) | Xcode/Metal | browser JIT | glslc/SPIR-V | OpenCL JIT | g++/intrinsics | XLA/Mosaic JIT | CANN build |
| Tensor core | mma.sync (sm80), wgmma (sm90), tcgen05 (sm100) | MFMA (CDNA), WMMA (RDNA3) | DPAS (Intel Xe) | tl.dot → vendor MMA | simdgroup matrix | subgroup matrix (vendor) | subgroup matrix (vendor) | DP4A / coopmat | AMX tiles | MXU | AI core (ACLNN) |
| Memory hierarchy | global→smem→registers/TMEM | global→LDS→registers | global→slm→registers | global→smem→registers (block) | device→threadgroup→thread | storage→workgroup@ | device→workgroup@ | global→local→private | global→L1/L2→AMX tile | HBM→VMEM→SMEM | HBM→AI core |
| Sync | mbarrier, __syncthreads, clusters | LDS barrier, wavefront | SYCL group barrier / named barrier (findings #4) | tl.debug_barrier | threadgroup barrier | workgroup barrier | subgroup barrier | workgroup barrier | OpenMP | compiler-managed | ACLNN stream |
| Numeric | FP32 acc; TF32/BF16/FP8/FP4 | FP32 acc; BF16/FP8 | FP32 acc; BF16/FP8 | FP32 acc; MX formats | FP32/FP16 acc | f32 acc | float acc | FP32/DP4A int | FP32/BF16 (AMX) | FP32 acc | FP32/BF16/INT8 |
| Version sensitivity | high (arch-specific kernels) | high (CDNA/RDNA gating) | medium (ICX version; findings #4 named barrier needs IGC>=2.36) | medium (Triton release drift) | medium (OS/GPU) | low-medium | medium | medium | medium (AMX availability) | medium | high (CANN version) |
</div>
**Not compared (no measured evidence):** speed, occupancy, achieved bandwidth/FLOPS. Per README, no backend is ranked and no speedup is inferred. Structural differences above are source-present; performance differences would require measured benchmarks (none presented here).

<a id="gaps-unsupported-missing-not-checked"></a>
## Gaps, unsupported, missing, not-checked [#](#gaps-unsupported-missing-not-checked)
- **DirectML:** no hand-written tensor kernel source in the clone (vendor `DirectML.dll` metacommands); `no-snippet-found` for kernel source. DxDispatch dispatch layer is source-present (host-side).- **Ascend / CANN:** vendor-primitive delegation (ACLNN/ATB); wrapper source present, kernel binary `not-checked`.- **WebGPU collectives:** no-snippet-found (no collective device code in clones).- **MUSA:** vendor wrapper (`ggml-musa/mudnn.cu` wraps `musa::dnn`); no hand-written kernel source beyond the wrapper.- **Hexagon / Ethos-U / zDNN:** vendor SNPE/QNN/ZDNN wrappers; no hand-written kernel source in clones.- **Triton associative scan:** Triton language supports scans; `no-snippet-found` for a dedicated `associative_scan` kernel file in `triton_kernels` (the `reduce.py` path covers reductions; a standalone scan kernel was not located — `not-checked`).- **`hisparse`:** no-snippet-found under that literal name (see long-tail table); sparse functionality present under other names.- **`RMS_NORM_MUL` / `RMS_NORM_MUL_ROPE`:** no-snippet-found as exact ggml op-name strings; the fused norm+mul is implemented (WebGPU `rms_norm_mul.wgsl`); op-name mapping `unverified`.- **PyTorch fused Adam (FusedAdam/FusedLion/FusedLamb):** in Apex/TransformerEngine, not in the pytorch clone; `no-snippet-found` for kernel source here.- **TensorRT-LLM XQA/FMHA core:** vendor cubins (NVIDIA Software License Agreement); `no-snippet-found` for source; convert kernels source-present.- **TFLite CL / OpenCL (tensorflow):** kernels catalogued in `kernels.md` but not excerpted in this atlas (`not-checked`); TFLite CL has no collectives.- **transformers / diffusers / mlc-llm / tgi / mindspore / sycl-compiler:** Python-level or compiler/vendor only; no hand-written tensor kernel source in clones (`no-snippet-found` / noted per family).
