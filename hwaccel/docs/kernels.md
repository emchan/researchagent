# Kernel Catalog by Backend

Kernels found in the cloned repositories, **sorted by hardware backend**, followed by
cross-backend comparisons of equivalent kernels. Every path below was enumerated from the
working trees under `git-repos/` (`ls`/`find`), and file counts are actual counts at HEAD.
Commit references (`hash`) resolve in `findings.db` / [`findings.md`](findings.md), and the
declared dependency that pulls each kernel library in is in [`dependencies.md`](dependencies.md).

## Master comparison — kernel families × backends

One row per kernel family, one column per hardware backend. Cells name a **verified representative
kernel / file** from the catalogued trees (`git-repos/`); `—` means no dedicated kernel was found in
the cloned tree, `via …` means the operation is delegated to a library or runtime. Shorter
per-family deep-dives (with commit hashes) follow in the next section.

| Kernel family | CUDA | ROCm / HIP | SYCL / oneAPI | Vulkan | OpenCL | Metal / MPS | DirectML | Triton | CPU / AMX | TPU / XLA | NPU / CANN | HPU / Gaudi | MUSA | WebGPU |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| **Dense GEMM (FP16/BF16)** | CUTLASS `70_blackwell_gemm`, `48_hopper_warp_specialized_gemm`; ggml `mmf.cu` | `ck_gemm_bfloat16.hip` (`USE_ROCM_CK_GEMM`); vLLM `q_gemm_rdna3_wmma.cu` | `sycl-tla/00_bmg_gemm`; `cute/tutorial/sgemm_1_sycl.cpp`; oneDNN grouped_mm | `mul_mm*.comp`, `mul_mat_stream_k_fixup.comp` | `mul_mat_f16_f32.cl`, `gemm_noshuffle_q4_k_f32.cl` | `mul_mm.metal`, `mul_mm_tensor.metal`; MPS `Matmul.mm`, `ScaledMM.mm` | DML matmul metacommand (`DirectML.dll`) | `triton_kernels/matmul.py` | oneDNN `dnnl_kernels.cpp`, `amx/mmq.cpp` | Pallas `matmul.py`, `megablox` | ACLNN gemm (`aclnn_ops.cpp`) | Habana GEMM (`op_builder/hpu`) | `mudnn.cu` (muDNN) | `mul_mat_reg_tile.wgsl`, `mul_mat_subgroup_matrix.wgsl` |
| **Quantized mat-vec / matmul** | ggml `mmvq.cu`, `mmvf.cu`, `mmq.cu`, `mmq-few.cu` | same ggml sources via hipcc, `GGML_HIP_MMQ_MFMA` | `mmvq.cpp`, `mmq.cpp` (DPAS), `fused-gemm.cpp` | `mul_mat_vec_q4_k.comp`, `mul_mmq*.comp`, `mul_mat_vecq.comp` | `mul_mv_f16_f32.cl`, `gemm_coopk_q4_k_q8_1_dp4a.cl` | `mul_mv.metal`, `mul_mv_mma.metal` | int4/int8 quantized GEMM metacommands | `triton_kernels/matmul.py`, Marlin/AWQ Triton kernels | `vec.cpp` quantized vec kernels, qnnpack | `megablox` (block-scaled) | ACLNN dequant+gemm | Gaudi int8 GEMM | `mudnn.cu` | `mul_mat_vec.wgsl` |
| **Grouped / MoE GEMM** | ggml `mmid.cu`, `topk-moe.cu`; vLLM `moe_wna16.cu`, `grouped_topk_kernels.cu` | `moe_q_gemm_rdna3.cu`, AITER MegaMoE, PyTorch CK group-GEMM heuristic (`be6edbd6b5c`) | `sycl-tla/04_bmg_grouped_gemm`, `09_bmg_grouped_gemm_f8`, oneDNN grouped_mm (`77b184a94e5`) | `mul_mat_id*.comp`, `count_experts.comp` | `gemm_moe_q4_k_q8_1_dp4a.cl`, `gemm_moe_mxfp4_f32.cl` | `mul_mm_tensor.metal` (indexed path) | `QuantizedLinearConvolution`, MoE metacommand graph | vLLM `vllm/kernels/triton/*`, SGLang MoE Triton | `cpu_fused_moe_int8.cpp`, `dynamic_4bit_int_moe_cpu.cpp` | `megablox`, `ragged_dot` | ACLNN grouped GEMM | `ebb26f0c` unquantized MoE + EP | `mudnn.cu` | `mul_mat_id.wgsl`, `mul_mat_id_gather.wgsl` |
| **Flash/prefill attention** | FA2 `flash_fwd_hdim*_sm80.cu`; FA3 `hopper/`; FA4 `flash_attn/cute/` | CK FMHA (`6936fc21ec2`); vLLM `rdna_prefill_attn.cu`, `octave_prefill_cdna.cu` | ggml `fattn.cpp`, `fattn-dpas.cpp`, `fattn-onednn.cpp`; `sycl-tla/06_bmg_flash_attention` | `flash_attn*.comp` (cm1/cm2, prefill, split-k reduce) | `flash_attn_f32_q8_0.cl`, `flash_attn_pv_direct.cl`, `flash_attn_f16.cl` | `fa_f16.metal`, `fa_tensor.metal`; MPS `Attention.mm` | DML fused attention metacommand | xFormers `triton_splitk`, SGLang `aiter_triton_mla.py` | `cpu_attn_amx.hpp`, FA3-CPU AMX+AVX (`96afbf4f37a`) | Pallas `flash_attention.py`, `paged_attention/` | ACLNN fused attention | TGI Gaudi fused attention | MUSA FA3 (`724e23c951`) | `flash_attn.wgsl`, `flash_attn_tile.wgsl` |
| **Decode attention** | FA2 `flash_bwd_*`, vLLM `csrc/attention/mla/` | `octave_decode_mfma_cdna.cu`, `octave_decode_wmma_rdna3.cu` | `fattn-tile.cpp`, `fattn-mkl.cpp` | `flash_attn_decode_phase_1/2.comp` | `flash_attn_q8_rows.cl` | `fa_vec_f16.metal`, `fa_vec_q8_0.metal` | DML attention graph | Pallas `ragged_paged_attention` | `cpu_attn_amx_fp8.hpp`, `mla_decode.cpp` | `paged_attention` | ACLNN attention | Gaudi MLA (`ebb26f0c`) | MUSA FA3 decode | `flash_attn_vec_split.wgsl` |
| **Paged / KV-cache attention** | vLLM `cache_kernels.cu`, `cache_kernels_fused.cu` | vLLM `rocm/attention_dispatch.cu`, `hip_flash_mla.py` (SGLang) | vLLM XPU `_xpu_ops.py` KV offload | ggml `get_rows_back.comp` | `get_rows.cl` | ggml `get_rows.metal` | DML KV staging (gpgmm) | SGLang `triton_backend.py` KV ops | `block_table.cpp` | `paged_attention` | ACLNN KV cache | Gaudi RoPE/cache cache | — | `get_rows.wgsl` |
| **Softmax** | ggml `softmax.cu`; PyTorch `SoftMaxKernel.cu` | hipified `softmax.cu` (shared source) | `softmax.cpp` | `softmax.comp`, `soft_max.comp` | `softmax_{f16,f32}.cl` | `softmax.metal`, MPS `SoftMax.mm` | DML softmax op | `triton_kernels/reduce.py` softmax path | `SoftMaxKernel.cpp` | XLA softmax fusion | ACLNN softmax | Gaudi softmax | `mudnn.cu` | `soft_max.wgsl` |
| **RMSNorm / LayerNorm** | ggml `norm.cu`; vLLM `layernorm_kernels.cu` | hipified `norm.cu` | `norm.cpp`, oneDNN norm | `rms_norm*.comp`, `norm.comp` | `rms_norm.cl` | `norm.metal`, MPS `RMSNorm.mm`/`Normalization.mm` | DML metacommand norm | xFormers `rmsnorm_kernels.py` | `layer_norm_kernel.cpp`, `group_norm_kernel.cpp` | XLA fusion | ACLNN rmsnorm | Gaudi layernorm | `mudnn.cu` | `rms_norm_mul.wgsl`, `row_norm.wgsl`, `group_norm.wgsl` |
| **RoPE / positional** | ggml `rope.cu`, `tsembd.cu`; vLLM `pos_encoding_kernels.cu` | hipified `rope.cu`; vLLM `fused_qknorm_rope_kernel.cu` | `rope.cpp`, `add-id.cpp` | `rope.comp`, `add_id.comp` | `rope.cl`, `add_id.cl` | `rope.metal`, MPS `GridSampler.mm` | DML graph op | Pallas (`jax/_src/pallas/primitives.py`) | `pos_encoding.cpp` | XLA fusion | ACLNN rope | Gaudi rope cache refine (`71990741`) | `mudnn.cu` | `rope.wgsl`, `timestep_embedding.wgsl` |
| **GeGLU / SiLU / GLU** | ggml `fusion.cu`; vLLM `activation_kernels.cu` | hipified `fusion.cu` | `fusion.cpp`, `element_wise.cpp` | `geglu.comp`, `reglu.comp`, `glu_head.comp` | `gelu.cl`, `expm1.cl` | `unary.metal`, MPS `Activation.mm` | DML activation metacommand | vLLM `fused_sigmoid_gate_mul.py` | `Activation.cpp`, `unary-ops.cpp` | XLA fusion | ACLNN gelu | Gaudi gelu | `mudnn.cu` | `glu.wgsl`, `unary.wgsl` |
| **get_rows / embedding** | ggml `getrows.cu`, `set-rows.cu` | hipified getrows | `getrows.cpp`, `set_rows.cpp` | `get_rows*.comp`, `set_rows.comp` | `get_rows.cl`, `set_rows.cl` | MPS `Embedding.mm`, `Indexing.mm` | DML gather op | `k_index_select_cat.py` (xFormers) | `index_select` oneDNN/ATen | Pallas gather | ACLNN embedding | Gaudi embedding | `mudnn.cu` | `get_rows.wgsl`, `set_rows.wgsl` |
| **Argmax / argsort / top-k** | ggml `argsort.cu`, `top-k.cu`, `top-k-mask.cu`; `top_k.cu` | hipified sorting; FlyDSL TopK (`06727185f91`) | `argsort.cpp`, `topk-radix.cpp`, `topk-moe.cpp` | `argsort*.comp`, `topk.comp` | `argsort.cl`, `argmax.cl` | `argsort.metal`, MPS `Sort.mm` | DML argmax/topk | `triton_kernels/topk.py`, vLLM `grouped_topk_kernels.cu` | `SortingKernel.cpp`, `topk_topp_sampler.cpp` | XLA sort/top-k | ACLNN topk | Gaudi sampling | `mudnn.cu` | `argmax.wgsl`, `argsort.wgsl` |
| **Cumsum / scans** | ggml `cumsum.cu` | gfx950/gfx1250 row-parallel cumsum (`1da6336ad21`) | `cumsum.cpp` | `cumsum*.comp` | `cumsum.cl` | MPS `ScanKernel.mm` | DML scan op | Triton associative scan | `ReduceOpsKernel.cpp` | XLA scan (`a48285a5614`) | ACLNN cumsum | Gaudi cumsum | `mudnn.cu` | `cumsum.wgsl` |
| **Conv2D / Conv3D** | ggml `conv2d*.cu`, `conv3d.cu`, `conv-transpose-1d.cu` | hipified conv; PyTorch CK conv | `conv2d.cpp`, `conv2d-dw.cpp`, `conv3d.cpp`, `conv2d-transpose.cpp` | `conv2d_mm.comp`, `conv3d_mm.comp`, `conv2d_dw.comp` | `conv2d.cl`, `conv2_dw.cl`, `conv2d_f16_f32.cl` | `conv.metal`, MPS `Convolution.mm` | DML `ConvolutionInteger`, `QuantizedLinearConvolution` | Triton conv templates | oneDNN conv | XLA conv | ACLNN conv | Gaudi conv | `mudnn.cu` | `conv2d.wgsl`, `conv2d_dw.wgsl`, `conv_transpose_1d.wgsl` |
| **Pooling** | ggml `pool1d.cu`, `pool2d.cu` | hipified pooling | `pool.cpp` | `pool1d.comp`, `pool2d.comp` | TFLite CL pooling kernels | `pool.metal`, MPS `Pooling.mm` | DML pooling op | Triton pooling | `AvgPoolKernel.cpp`, `MaxPoolKernel.cpp` | XLA pooling | ACLNN pooling | Gaudi pooling | `mudnn.cu` | `pool1d.wgsl`, `pool2d.wgsl` |
| **im2col / col2im** | ggml `im2col.cu`, `col2im-1d.cu` | hipified im2col | `im2col.cpp`, `col2im-1d.cpp` | `im2col.comp`, `im2col_3d.comp`, `col2im_1d.comp` | TFLite CL im2col task | MPS `UnfoldBackward.mm` | DML reshape/gather graph | Triton tiling | `IM2COL` ATen CPU | XLA gather | ACLNN im2col | Gaudi im2col | `mudnn.cu` | `im2col.wgsl`, `col2im_1d.wgsl` |
| **Quantize / dequantize** | ggml `quantize.cu`, `convert.cu`, `fp8.cu` | hipified quantize | `quantize.cpp`, `convert.cpp`, `dequantize.hpp` | `quantize_q8_1.comp`, `dequant_*.comp` (all quant types) | `cvt.cl`, `dequant*` | `quantize.metal` | DML int4/int8 dequant metacommand | vLLM quantization Triton kernels | `repack.cpp`, `quants.h` | `megablox` MXFP4 | ACLNN quantize | Gaudi quantizer | `mudnn.cu` | `quantize_q8.wgsl` |
| **Copy / convert / cast** | ggml `cpy.cu`, `convert.cu`; vLLM `cuda_view.cu` | hipified cpy; `hipMemImport...` | `cpy.cpp`, `convert.cpp` | `cpy.comp`, `contig_copy.comp` | `cpy.cl`, `cvt.cl` | MPS `Copy.mm`, `misc.metal` | DML resource staging (UMA heaps) | Triton copy kernels | `vec.cpp` copy loops | XLA bitcast/gather | ACLNN copy | Gaudi copy | `mudnn.cu` | `cpy.wgsl`, `set.wgsl` |
| **Elementwise add/mul/scale** | ggml `add.cu`, `acc.cu`, `scale.cu` | hipified elementwise | `add-id.cpp`, `binbcast.cpp`, `element_wise.cpp` | `add.comp`, `mul.comp`, `scale.comp` | `add.cl`, `mul.cl` (TFLite CL elementwise) | `binbcast.metal`, MPS `BinaryOps.mm` | DML binary metacommand | `triton_kernels/reduce.py` family | `binary-ops.cpp`, `vec.cpp` | XLA fusion | ACLNN add/mul | Gaudi elementwise | `mudnn.cu` | `binary.wgsl`, `scale.wgsl` |
| **Reductions (sum/mean/argmax)** | ggml `sum.cu`, `sumrows.cu`, `mean.cu` | hipified reductions | `norm.cpp`, `topk-radix.cpp` | `sum.comp`, `argmax.comp` | TFLite CL reductions | `reduce.metal`, MPS `ReduceOps.mm` | DML reduction metacommand | `triton_kernels/reduce.py` | `ReduceOpsKernel.cpp`, `ReduceAllOpsKernel.cpp` | XLA reduce | ACLNN reduce | Gaudi reduce | `mudnn.cu` | `sum_rows.wgsl`, `argmax.wgsl` |
| **Linear attention (GDN / SSM / WKV / GLA)** | ggml `gated-delta-net.cu`, `gated-delta-net-mma.cu`, `ssm-conv.cu`, `ssm-scan.cu`, `wkv.cu` | hipified GDN/SSM | `gated_delta_net.cpp`, `wkv.cpp`, `gla.cpp` | `gated_delta_net*.comp`, `dsv4_hc_*.comp` | `gated_delta_net.cl`, `dsv4_hc.cl` | `gated_delta_net.metal`, `ssm.metal`, `wkv.metal` | DML graph ops | vLLM `rdna35_gdn_chunked.cu` (ROCm) | `cpu_fused_moe` / GDN state on AMX (`c6c33f2b1f`) | Mamba/SSM XLA kernels | ACLNN recurrent ops | Gaudi GDN | — | `gated_delta_net.wgsl`, `ssm_conv.wgsl`, `ssm_scan.wgsl` |
| **Collectives (all-reduce / all-gather)** | NCCL `prims_ll.h`, `prims_ll128.h`, `prims_simple.h`, `symmetric/`; MSCCL `msccl_interpreter.h` | RCCL `prims_ll*.h`, `alltoall_gda.h`, `msccl_kernel_impl.h` | oneCCL (`tensorflow`), XCCL (`tgi`), SHM kernels (`sglang`) | Vulkan(NCCL) CI only (`b16f15350`) | TFLite CL no collectives | MPS nonblocking isend/irecv (`9311fd559`) | DML device graph, no NCCL equivalent | `triton_kernels/distributed.py` | Gloo, `shm.cpp`, MPI | XLA all-reduce / `all_gather.py` | HCCL via CANN | Gaudi CCL | `mudnn.cu` | — |
| **Optimizer step (Adam / AdamW)** | ggml `opt-step-adamw.cu`, `opt-step-sgd.cu` | hipified optimizer kernels | `opt-step.cpp` | `opt_step_adamw.comp`, `opt_step_sgd.comp` | TFLite CL training ops | MPS `FusedAdamKernel.mm`, `FusedAdamWKernel.mm` | DML optimizer op | Triton Adam kernels | `csrc/cpu/adam.cpp`, GIL-release (`71ee91cf2`) | XLA optimizer fusion | NPU fused LAMB/Lion (`2b14a066b`) | Gaudi fused Adam | — | — |

**How to read the large table.** A cell is the *representative* kernel in that repo/backend, not an
exhaustive list; the surrounding sections give the full file inventories and the commit evidence.
`via …` cells delegate to a vendor runtime (cuDNN/MIOpen/oneDNN/ACLNN/DirectML.dll) rather than
shipping hand-written kernels. Empty-ish backends (WebGPU, MUSA) genuinely cover fewer op families
in these clones — see `ggml-webgpu/` (53 WGSL shaders) and `ggml-musa/mudnn.cu`.

## Backend index

| Backend | Projects carrying kernels | Kernel location (verified) |
|---|---|---|
| CUDA (NVIDIA) | pytorch, tensorflow, vllm, sglang, xformers, flash-attention, sageattention, cutlass, deep-ep, deep-gemm, nccl, msccl, thunderkittens, megakernels, cuda-tile, llama-cpp | `pytorch/aten/src/ATen/native/cuda/` (222 `.cu`), `llama-cpp/ggml/src/ggml-cuda/` (309 `.cu`/`.cuh`), `vllm/csrc/`, `cutlass/examples/` |
| ROCm / HIP (AMD) | pytorch, vllm, sglang, xformers, flash-attention, tensorflow, llama-cpp, rccl, triton, directml | `pytorch/aten/src/ATen/native/hip/`, `vllm/csrc/rocm/`, `triton/third_party/amd/`, `rccl/src/device/`, `tensorflow/third_party/xla/xla/stream_executor/rocm/` |
| SYCL / oneAPI (Intel) | sycl-tla, sycl-compiler, llama-cpp, pytorch (XPU), vllm (XPU), sglang, tensorflow | `sycl-tla/examples/`, `llama-cpp/ggml/src/ggml-sycl/` (179), `sycl-compiler/sycl/`, `pytorch/aten/src/ATen/native/xpu/` |
| Vulkan | llama-cpp, pytorch, tensorflow (API level) | `llama-cpp/ggml/src/ggml-vulkan/vulkan-shaders/` (206), `pytorch/aten/src/ATen/native/vulkan/glsl/` (120) |
| OpenCL | llama-cpp, tensorflow (TFLite) | `llama-cpp/ggml/src/ggml-opencl/kernels/` (295 `.cl`), `tensorflow/tensorflow/lite/delegates/gpu/cl/kernels/` |
| Metal / MPS (Apple) | pytorch, llama-cpp, tensorflow | `pytorch/aten/src/ATen/native/mps/operations/` (77 `.mm`), `llama-cpp/ggml/src/ggml-metal/kernels/` (39 `.metal`), `tensorflow/tensorflow/lite/delegates/gpu/metal/` |
| DirectML / DirectX 12 | directml | `directml/Libraries/DirectMLX.h`, `directml/DxDispatch/`, `directml/Python/`, `directml/Samples/` |
| Triton (portable GPU DSL) | triton, pytorch, xformers, vllm, sglang, jax, tensorflow | `triton/python/triton_kernels/triton_kernels/`, `xformers/xformers/ops/_triton/`, `vllm/vllm/kernels/triton/` |
| CPU / SIMD (AVX, AMX, NEON/SME, RVV, VSX, VXE) | pytorch, llama-cpp, vllm, sglang, tensorflow, deepspeed | `pytorch/aten/src/ATen/native/cpu/` (64), `llama-cpp/ggml/src/ggml-cpu/` (incl. `amx/`), `vllm/csrc/cpu/` |
| TPU / XLA (Google) | jax, vllm, transformers | `jax/jax/experimental/pallas/ops/tpu/`, `vllm/vllm/platforms/tpu.py` |
| NPU / CANN (Huawei) | llama-cpp, sglang, deepspeed | `llama-cpp/ggml/src/ggml-cann/`, `deepspeed/op_builder/npu/`, `deepspeed/csrc/` |
| HPU / Gaudi (Habana) | deepspeed, tgi | `deepspeed/op_builder/hpu/`, `tgi/server/` Gaudi backend |
| Neuron / Trainium (AWS) | transformers, diffusers, vllm, tgi | `vllm/vllm/platforms/`, `transformers` neuron compile path |
| MUSA (Moore Threads) | llama-cpp, sglang | `llama-cpp/ggml/src/ggml-musa/mudnn.cu` |
| WebGPU | llama-cpp | `llama-cpp/ggml/src/ggml-webgpu/` (53 `.wgsl` + `.tmpl`) |
| Hexagon / Ethos-U / zDNN | llama-cpp | `llama-cpp/ggml/src/ggml-hexagon/htp/`, `ggml-et/et-kernels/src/`, `ggml-zdnn/` |
| Collectives | nccl, rccl, msccl, deep-ep, deepspeed | `nccl/src/device/`, `rccl/src/device/`, `msccl/src/collectives/device/`, `deep-ep/csrc/`, `deepspeed/csrc/comm/` |

---

## 1. CUDA kernels

**PyTorch** — `aten/src/ATen/native/cuda/` (222 `.cu`), one file per op family:
`AbsKernel.cu`, `Activation{Elu,Gelu,Glu,Silu,Softplus,Mish,Prelu,Hard*}Kernel.cu`,
`AveragePool2d.cu`/`AveragePool3d.cu`, `AdaptiveAveragePooling*.cu`, `BatchLinearAlgebraEig.cu`,
`Binary{Bitwise,DivFloor,DivTrue,DivTrunc,Geometric,LogicalOps,MiscBackward,Mul,Remainder,ShiftOps}Kernels.cu`,
`AmpKernels.cu`, `Bucketization.cu`, `Col2Im.cu`, `CUDAScalar.cu`; attention/SDPA kernels live in
`aten/src/ATen/native/transformers/cuda/` (`attention.cu`, `attention_backward.cu`,
`flash_attn/`, `mem_eff_attention/`, `sdp_utils.cpp`) with ROCm and XPU siblings in
`transformers/hip/` and `transformers/xpu/`, and quantized kernels in
`aten/src/ATen/native/quantized/cuda/`.
Graph + memory machinery: `aten/src/ATen/cuda/CUDAGraph.cpp`, CUDA-graph trees
(`pytorch 1de82c1247e`), AOTI graph manager (`pytorch 84d2ed18688`, `53b8994d96a`,
`e361c411356`), allocator-capture fixes (`pytorch df5fb4949fa`, `06c79b1e5b4`).

**llama.cpp** — `ggml/src/ggml-cuda/` (309 files): `mmf.cu` (fp matmul),
`mmq.cu`/`mmq-few.cu`/`mmvq.cu`/`mmvf.cu`/`mmid.cu` (quantized matmul, mat-vec, MoE-indexed),
`fattn.cu`/`fattn-tile.cu` (flash attention), `softmax.cu`, `rope.cu`, `tsembd.cu`, `norm.cu`,
`dsv4-hc.cu`, `gated_delta_net.cu`/`gated-delta-net-mma.cu`, `wkv.cu`,
`ssm-conv.cu`/`ssm-scan.cu`, `lightning-indexer.cu`, `inkling2.cu`, `top-k.cu`,
`top-k-mask.cu`, `topk-moe.cu`, `moe-weighted-reduction.cu`, `quantize.cu`, `convert.cu`,
`fp8.cu`, `allreduce.cu`, `opt-step-adamw.cu`, `opt-step-sgd.cu`, `cumsum.cu`, `argsort.cu`,
`conv2d.cu`/`conv2d-dw.cu`/`conv2d-transpose.cu`/`conv3d.cu`/`conv-transpose-1d.cu`,
`pool1d.cu`/`pool2d.cu`, `im2col.cu`/`col2im-1d.cu`, `cpy.cu`, `getrows.cu`, `set-rows.cu`,
`out-prod.cu`, `roll.cu`, `solve_tri.cu`, `sumrows.cu`, `binbcast.cu`, `clamp.cu`, `fill.cu`,
`mean.cu`, `sum.cu`, `pad.cu`, `upscale.cu`, `softcap.cu`, `snake.cu`, `fwht.cu`, `gla.cu`,
`fusion.cu`, `hisparse`/`batch-copy.cu`, `sleep.cu`.
Feature switches: `GGML_CUDA`, `GGML_CUDA_GRAPHS`, `GGML_CUDA_FA`, `GGML_CUDA_NO_VMM`,
`GGML_CUDA_NCCL`, `GGML_CUDA_FORCE_MMQ`, `GGML_CUDA_FORCE_CUBLAS`.

**FlashAttention** — `csrc/flash_attn/src/` generated SM80 instances per
(head-dim × dtype × causal): `flash_{fwd,bwd}_hdim{32,64,128,192,256}_{fp16,bf16}[_causal]_sm80.cu`,
`flash_fwd_combine.cu`, `flash_prepare_scheduler.cu`; Hopper in `hopper/`; FA4/Blackwell as
CuTe-DSL Python in `flash_attn/cute/`.

**CUTLASS** — header templates `include/cutlass/gemm/kernel/default_gemm*.h` (universal,
grouped, sparse, split-K, stream-K, with-visitor / broadcast / k-reduction, rank-K, symm, gemv)
+ examples: Hopper `48_hopper_warp_specialized_gemm`, `54/67/68` FP8 warp-specialized
(+blockwise scaling), `55/69` mixed-dtype, `57` grouped, `62` sparse, `88_hopper_fmha`,
`111_hopper_ssd`; Blackwell `70–95` (`72` narrow-precision FP4/FP8, `77_blackwell_fmha`,
`92_blackwell_moe_gemm`, `93_blackwell_low_latency_gqa`, `82_blackwell_distributed_gemm`,
`88` green-context, `112_blackwell_ssd`); Rubin `121_rubin_data_driven_sync_gemm`.

**DeepGEMM** — `deep_gemm/include/deep_gemm/` SM90 (WGMMA) and SM100 (tcgen05/TMEM, UMMA,
2-CTA cluster, TMA multicast) FP8/FP4 grouped GEMMs, Mega-MoE fused kernel, FP4 indexer,
paged sparse MQA logits, weight-gradient kernels (`deep-gemm 04278f6`, `59f2c07`, `80ceeb2`).

**DeepEP** — `csrc/kernels/` intranode NVLink dispatch/combine, internode NVSHMEM + IBGDA RDMA
low-latency kernels, CUDA-graph-capturable variants (`deep-ep 92fe2de`, `a8299ca`, `9249c25`).

**NCCL** — `src/device/`: `common.cu`, `onerank.cu`, `work.cuh`, `all_reduce.h`, `all_gather.h`,
`all_gather_v.h`, `reduce.h` + `reduce_kernel.h`, `reduce_scatter.h`, `broadcast.h`,
`sendrecv.h`, protocols `prims_ll.h`/`prims_ll128.h`/`prims_simple.h`, `op128.h`,
`general/`, `network/`, `symmetric/`. Host side: `src/transport/` (`net_ib`, `coll_net.cc`,
`multicast.cc`, `mc_arena.cc`), `src/register/`, `src/mnnvl.cc`, `src/sym_kernels.cc`.

**MSCCL** — `src/collectives/device/`: `msccl_interpreter.h` (executes XML/MSCCLang schedules
on NCCL primitives), `prims_ll.h`/`prims_ll128.h`/`prims_simple.h`, `reduce_kernel.h`,
`stride_copy.cu`, `all_to_all.h`, `all_reduce.h`/`all_gather.h`/`reduce_scatter.h`. Host side:
`src/graph/topo.cc` + `src/graph/xml.cc` parse and register algorithms, `src/enqueue.cc`
selects one by size/protocol. CUDA-only (built on NCCL; no ROCm/SYCL path).

**ThunderKittens** — `include/` (`kittens.cuh`, `ops/`, `types/`, `pyutils/`, `based/`,
`common/`) and `kernels/`: `attention`, `gemm`, `fftconv`, `flux`, `hedgehog`, `layernorm`,
`linear_attention`, `mamba2`, `parallel`, `rotary`, `based`; `demos/{llama,qwen,lolcats,configs}`.

**MegaKernels** — `include/`: `megakernel.cuh`, `controller/`, `consumer.cuh`, `loader.cuh`,
`storer.cuh`, `launcher.cuh`, `config.cuh`, `noop.cuh`, `util.cuh`;
`demos/low-latency-llama/` (`llama.cu`, `attention_partial.cu`, `attention_reduction.cu`,
`matvec_adds.cu`, `matvec_pipeline.cuh`, `rms_lm_head.cu`, `rms_matvec_rope_append.cu`,
`upgate.cu`, `llama.cuh`, `Makefile`) with the Python megakernel VM in
`megakernels/demos/latency|throughput` (`instructions.py`, `python_vm.py`, `scheduler.py`,
`mk.py`) — one persistent
kernel executes the whole forward pass.

**SGLang** — CUDA kernels ship as the separate `sgl-kernel`/`sglang-kernel` wheel
(pinned `sglang-kernel==0.4.11` in `python/pyproject.toml`); `3rdparty/amd/` holds the AMD
build. In-tree Python/Triton kernels live under `python/sglang/srt/layers/`.

**TensorFlow** — XLA:GPU emitters in `tensorflow/third_party/xla/xla/backends/gpu/`
(codegen, `autotuner/triton`, `collectives/oneccl_communicator.h`), cuDNN/cuBLAS/cuBLASLt
bindings, ROCm stream-executor at
`tensorflow/third_party/xla/xla/stream_executor/rocm/`.

**vLLM** — `csrc/`: `activation_kernels.cu`, `cache_kernels.cu`, `cache_kernels_fused.cu`,
`layernorm_kernels.cu`, `layernorm_quant_kernels.cu`, `pos_encoding_kernels.cu`, `sampler.cu`,
`vocab_parallel_embedding_kernels.cu`, `cuda_utils_kernels.cu`, `custom_all_reduce.cu`,
`custom_all_gather_reduce_scatter.cu`, `cumem_allocator.cpp` (VMM), `csrc/attention/`
(`merge_attn_states.cu`, `dcp_utils/`, `dsa/`, `mla/`, `octave_attn.cu`), `csrc/moe/`
(`topk_softmax_kernels.cu`, `grouped_topk_kernels.cu`, `moe_wna16.cu`, `marlin_moe_wna16/`,
`permute_unpermute_kernels/`), `csrc/quantization/` (marlin, awq, fp8, gptq, cutlass extensions),
model-fused KV kernels (`fused_qknorm_rope_kernel.cu`,
`fused_deepseek_v4_qnorm_rope_kv_insert_kernel.cu`, `fused_kimi_k3_mla_key_concat_kv_cache_kernel.cu`),
`fp32_router_gemm.cu`, `ngram_embedding_kernels.cu`, `hisparse_kernels.cu`.

---

## 2. ROCm / HIP kernels

- **PyTorch** — ROCm builds hipify the CUDA kernels, plus AMD-only sources in
  `aten/src/ATen/native/hip/` (`bgemm_kernels`, `ck_bgemm.h`, `ck_bgemm_bfloat16.hip`,
  `ck_gemm.h`, `ck_gemm_bfloat16.hip`, …) driven by `USE_ROCM_CK_GEMM`, `USE_ROCM_CK_SDPA`,
  `USE_ROCM_CK_SDPA_GFX11`, `USE_ROCM_CK_SDPA_GFX12`; the CK and AITER kernel bodies are pulled in
  as `third_party/composable_kernel` / `third_party/aiter` submodules (declared in
  `third_party/.gitmodules`, not fetched in this clone). Findings: allocator fd-form runtime choice (`f2a2d5338c8`,
  `205e1e1fca6`), graph node priority on ROCm 10.2+ (`747a7b004a0`), gfx942 CK FMHA instances
  (`6936fc21ec2`), gfx950/gfx1250 cumsum/cumprod (`1da6336ad21`), FlyDSL TopK (`06727185f91`),
  MoRI EP backend (`fd770cc55b3`), group-GEMM heuristic (`be6edbd6b5c`).
- **llama.cpp** — `ggml/src/ggml-hip/` contains **only `CMakeLists.txt`**: the HIP backend
  compiles the same 309 CUDA kernel sources with hipcc/clang (MMQ→MFMA/WMMA). GCN-specific
  sparse flash-attention was added inside `ggml-cuda/` (`bb5aacd61`). Switches: `GGML_HIP`,
  `GGML_HIP_GRAPHS`, `GGML_HIP_RCCL`, `GGML_HIP_NO_VMM`, `GGML_HIP_MMQ_MFMA`,
  `GGML_HIP_EXPORT_METRICS`.
- **vLLM** — `csrc/rocm/`: `attention_dispatch.cu`, `q_gemm_rdna3.cu`, `q_gemm_rdna3_wmma.cu`,
  `moe_q_gemm_rdna3.cu`, `moe_w4a8_decode_rdna3.cu`, `mxfp4_w4a8_gemv_rdna3.cu`,
  `qdq_4_rdna3.cuh`, `rdna_prefill_attn.cu`, `rdna_decode_attn.cu`, `rdna_registry.cu`,
  `rdna_attn_{common,instances,launch,types}`, `rdna{35}_gdn_chunked.cu`, `skinny_gemms*`
  (int4 N1–N8, split-K), `quickreduce/`; AITER bindings in `vllm/_aiter_ops.py`,
  `vllm/kernels/aiter_ops.py`, platform in `vllm/platforms/rocm.py` +
  `rocm_device_memory.py`.
- **SGLang** — `python/sglang/srt/layers/attention/`: `aiter_backend.py`,
  `aiter_mla_gluon.py`, `aiter_triton_mla.py`, `aiter_utils.py`, `hip_flash_mla.py`,
  `triton_backend_hip.py`, `triton_draft_hip.py`, `deepseek_v4_backend_hip_radix.py`,
  `attn_residual_hip.py`.
- **Triton** — `third_party/amd/` (compiler, `driver.c`/`driver.py`, `include/`, `lib/`):
  CDNA4/CDNA5 & gfx1250 TDM copies, LDS/partition layouts, WMMA, `libdevice.ffs`
  (`24667335dc`, `edb9e623fb`, `d98b6b2a93`, `ecd97a63d1`).
- **RCCL** — `src/device/`: `common.cu`, `onerank.cu`, `all_reduce.h`, `all_gather.h`,
  `reduce.h`/`reduce_kernel.h`, `reduce_scatter.h`, `broadcast.h`, `sendrecv.h`,
  `prims_ll.h`/`prims_ll128.h`/`prims_simple.h`, `op128.h`, `symmetric/`, plus AMD-only
  `alltoall_gda.h`, `alltoall_pivot.h`, `msccl_kernel_impl.h`, `rccl_metadata.h`, `rccl_ptr.h`;
  host side `src/transport/`, `src/msccl.cc`, `src/rccl_wrap.cc`, `src/enhcompat.cc`.
- **FlashAttention / xFormers** — `flash-attention/setup.py` exposes `BUILD_TARGET=rocm` with
  `ROCM_BACKEND ∈ {triton, ck}` and `FLASH_ATTENTION_USE_SYSTEM_AITER` (`9c6d9297`); xFormers
  keeps AMD attention kernels (`9a2cd3ef`, `836cd905`, `baf5eb1f`, `08d670ad`).
- **TensorFlow** — `tensorflow/third_party/xla/xla/stream_executor/rocm/`, ROCm CI in
  `tensorflow/tools/ci_build/linux/rocm/`; findings: gfx950 non-temporal cache hints
  (`e8cf9e2f5ed`), exportable VMM handles (`033acd43118`), device warp-size coalescing
  (`af20b750377`).
- **DirectML (adjacent AMD/Intel/NPU path)** — see §7.

---

## 3. SYCL / oneAPI kernels

- **SYCL-TLA** — Xe arch layer `include/cute/arch/copy_xe_2d.hpp`, named barriers, SPIR-V
  scopes, plus example kernels: `00_bmg_gemm`, `01_bmg_gemm_with_collective_builder`,
  `02_bmg_gemm_mixed_dtype`, `03_bmg_gemm_streamk`, `04_bmg_grouped_gemm`,
  `05_bmg_gemm_with_epilogues`, `06_bmg_flash_attention`, `07_bmg_dual_gemm`, `08_bmg_gemm_f8`,
  `09_bmg_grouped_gemm_f8`, `10_bmg_grouped_gemm_mixed_dtype`, `11_xe20_cutlass_library`,
  `12_xe20_moe_gemm_cute_interface`, `13_bmg_gemm_bias`, `50_xe35_block_scaled_gemm`,
  `51_xe35_block_scaled_grouped_gemm` (`examples/{cute,generics,nv_sycl,python,common}`).
- **llama.cpp** — `ggml/src/ggml-sycl/` (179): `mmq.cpp`, `mmvq.cpp`, `dmmv.cpp`,
  `gemm.hpp`, `fused-gemm.cpp`, `fused-gemm-esimd.cpp`, `esimd.hpp`, `fattn.cpp`, `fattn-tile.cpp`,
  `fattn-dpas.cpp`, `fattn-mkl.cpp`, `fattn-onednn.cpp`, `fattn-sparse.cpp`, `fattn-vec.hpp`,
  `norm.cpp`, `softmax.cpp`, `rope.cpp`, `binbcast.cpp`, `element_wise.cpp`,
  `conv.cpp`, `conv2d.cpp`, `conv2d-dw.cpp`, `conv2d-transpose.cpp`, `conv3d.cpp`, `pool.cpp`,
  `topk-radix.cpp`, `topk-moe.cpp`, `cumsum.cpp`, `getrows.cpp`, `set_rows.cpp`, `outprod.cpp`, `add-id.cpp`,
  `concat.cpp`, `cpy.cpp`, `convert.cpp`, `count-equal.cpp`, `cross_entropy_loss.cpp`,
  `dsv4-hc.cpp`, `gated_delta_net.cpp`, `wkv.cpp`, `gla.cpp`, `fusion.cpp`, `fwht.cpp`,
  `lightning-indexer.cpp`, `im2col.cpp`, `col2im-1d.cpp`, `opt-step.cpp`, `quantize.cpp`,
  `pad.cpp`, `pad_reflect_1d.cpp`, `repeat_back.cpp`, `set.cpp`, `argsort.cpp`,
  `dequantize.hpp`, `mem.cpp`, `memtrace.cpp`, `backend.hpp`,
  `dpct/` (CUDA-compat layer).
- **PyTorch XPU** — op implementations live in the pinned external repo
  (`third_party/xpu.txt` → commit `67fe92aaf457507cddb6dcdd6d08ff182da4ad83`, i.e.
  `torch-xpu-ops`); in-tree dispatch in `aten/src/ATen/native/xpu/`. Findings: oneDNN SDPA
  training (`10ae82bf67b`), oneDNN grouped_mm (`77b184a94e5`, `4d7385b5650`), XPU
  `pin_memory` (`5d781579b3d`), pinned `from_blob` fix (`78e5a04f4e8`).
- **SGLang Intel** — `python/sglang/srt/layers/amx_utils.py`,
  `python/sglang/srt/layers/attention/intel_amx_backend.py`,
  `python/sglang/srt/layers/quantization/w8a8_int8.py` XPU paths, `vllm-xpu-kernels` wheel for
  vLLM; `xpu_backend.py` attention.
- **SYCL compiler/runtime** — `sycl-compiler/sycl/` (device runtime, USM, graphs),
  `sycl-compiler/unified-runtime/` (UR loader + adapters incl. Level Zero), `sycl-compiler/mlir/`
  (AMX/Joint-Matrix lowering), `sycl-compiler/llvm-spirv/`, `libsycl`, `sycl-jit`. Findings:
  USM address-range handle (`9cb6520984`), USM handler counterparts (`7ef4d465d8`), async-alloc
  fast paths (`95ed219971`, `763da34694`, `16fff99e15`), graph record/replay (`51b7323ddc`,
  `74eda9c0f2`), PDL spec (`862a847e07`), FP8/FP4 Joint Matrix on CRI (`93d48619f1`).
- **vLLM XPU** — `vllm/platforms/xpu.py`, `vllm/_xpu_ops.py`, `requirements/xpu.txt`
  (`triton==3.9.0+xpu`, `vllm-xpu-kernels`). vLLM first built its Intel path on **IPEX**
  (IPEX-optimized Punica LoRA wrapper `ec261b0291`, custom MoE routing in IPEX `6e97eccf5d`,
  AWQ skipped-layer fix `f37e8938d2`, torch+IPEX 2.9 bump `b8328b49fb`) and then **deprecated
  IPEX in favour of `vllm-xpu-kernels`** (`e10604480b`, cleanup `cb9574eb85`).
- **IPEX (Intel Extension for PyTorch) as a kernel supplier** — the same migration recurs across
  the ecosystem: TGI used IPEX for MoE (`a5ecd6e5` Mixtral/Phi-MoE), flash LLM/VLM
  (`459fbdeb`), FP8 KV-cache / softcap / sliding-window (`51a0b9d1`) and CPU/XPU stack bumps
  (`feaa2477`, `892a26e5`), with Triton as the fallback where IPEX had no GPTQ path
  (`6624fec1`); Transformers/Diffusers dropped IPEX once PyTorch ≥ 2.6 covered it (`94ae1ba5b5`,
  `683c3e9f3e`, `e2bdc13375`, `b2816da802`), DeepSpeed likewise (`d8e15da43`), and PyTorch
  exported symbols so IPEX could build on Windows (`3112d2a2b68`) before removing the in-tree
  IPEX Dynamo backend (`d62a80adc34`). **Net effect: IPEX kernels were replaced by upstream
  PyTorch XPU/SYCL, Triton, and vendor kernel packages.**
- **TensorFlow oneAPI** — `tensorflow/third_party/xla/third_party/oneccl/`,
  `xla/backends/gpu/collectives/oneccl_communicator.h`, Intel Triton hook under
  `third_party/xla/third_party/triton/intel_xpu/` (`491cd4a15dd`, `281d38c5ecd`, `9effe926488`).

---

## 4. Vulkan kernels

- **llama.cpp** — `ggml/src/ggml-vulkan/vulkan-shaders/` (206 `.comp`/`.glsl`):
  matmul family `mul_mat_vec_{base,iface,nc,iq1_s,iq2_xs,iq3_xxs,iq4_xs,q2_k,q3_k,q4_k,q5_k,q6_k,tq1_0,tq2_0}`,
  `mul_mat_vecq*`, `mul_mmq*` (`mul_mmq_funcs`, `mul_mmq_cm1*`), `mul_mm*` (`mul_mm_funcs`,
  `mul_mm_id_funcs`, `mul_mm_cm2`), `mul_mat_scale`, `mul_mat_split_k_reduce`,
  `mul_mat_stream_k_fixup`; attention `flash_attn{,_base,_cm1,_cm1_flip,_cm2,_prefill,_decode_phase_1,_decode_phase_2,_split_k_reduce,_sparse_compact,_dequant,_mask_opt,_mmq_funcs}`,
  `fa_types`; `softmax`, `rms_norm{,_back,_part}`, `norm`, `rope`/`add_id`, `get_rows{,_back,_quant}`,
  `dequant_{q2_k,q4_0,q4_k,q5_k,q6_k,q8_0,iq1_s,iq2_s,iq2_xs,iq2_xxs,iq3_s,iq3_xxs,iq4_nl,iq4_xs,iq1_m,tq1_0,tq2_0,f8_e4m3,mxfp4,nvfp4,f32}`,
  `conv2d_mm`, `conv3d_mm`, `conv2d_dw`, `conv_transpose_1d`, `col2im_1d`, `pool1d`/`pool2d`,
  `im2col{,_3d}`, `argsort{,_large}`, `topk`, `cumsum{,_multipass1,_multipass2}`,
  `gated_delta_net{,_cm,_cm2}`, `fwht`, `gla`, `glu_{head,main}`, `geglu`, `reglu`,
  `opt_step_adamw`, `opt_step_sgd`, `quantize_q8_1`, `multi_add`, `dsv4_hc_{pre,post,comb}`,
  `cross_entropy_loss`, `feature-tests`. Host side: `ggml/src/ggml-vulkan/` (`ggml-vulkan.cpp`,
  `ggml-vulkan-common.h`, memory allocator, pipeline cache). Notable kernel work: stream-K
  `MUL_MAT` (`573aa89de`), mixed-sign integer dots enabling MMQ (`7a4117eef`), RDNA4 mat-vec
  tuning for Q3_K/Q5_K/IQ4_XS (`fb7090df5`), coopmat2 gated-delta-net (`3b103f75e`) plus a
  chunked GDN implementation (`16f80bd0c`), RMS_NORM_MUL_ROPE loop-control optimization
  (`c0b97be0b`), non-contiguous `SCALE` src (`8a97fa98a`), ssm_scan state size 96
  (`d141011c2`), FA compact bias for Inkling-2 Mini (`f89a243d5`), storage-only-FP16 zero in
  DIAG/TRI (`ecafc6714`); and driver-workaround fixes — unrolling FA coopmat1 around an AMD
  Windows driver bug (`362ac9297`), RDNA1 architecture misclassification by Windows drivers
  (`46ba8b700`), subgroup arithmetic disabled on Qualcomm drivers (`8bf88ba93`), unaligned-range
  memset on non-UMA devices (`b05204927`), empty-conv3d validation error (`d67b7a99d`).
- **PyTorch** — `aten/src/ATen/native/vulkan/` (`api/`, `impl/`, `ops/`) with
  `vulkan/glsl/` (120 shaders: `abs.glsl`, `adaptive_avg_pool2d.glsl`, `avg_pool2d.glsl`,
  `batchnorm.glsl`, `binary_op_{scalar,tensor}.glsl`, `cat_feature.glsl`, `clamp.glsl`,
  `conv{1d,2d,2d_dw,2d_pw,transpose2d}.glsl`, `dequantize.glsl`, `gelu_tanh.glsl`,
  `glu_channel.glsl`, `image_to_nchw*.glsl`, `leaky_relu.glsl`, `lerp.glsl`, …) and
  `third_party/VulkanMemoryAllocator` submodule — declared against
  `GPUOpen-LibrariesAndSDKs/VulkanMemoryAllocator.git` (i.e. AMD's VMA), not fetched in this clone.
- **TensorFlow Lite** — Vulkan is exposed through the GPU delegate API
  (`tensorflow/lite/delegates/gpu/api.h` defines `VulkanBuffer`, `VULKAN_BUFFER`/`VULKAN_TEXTURE`
  and the Vulkan delegate entry point) with headers vendored at `third_party/vulkan_headers`
  (`lite/tools/cmake/modules/Findvulkan_headers.cmake`); the shader/task library is shared with
  the GL/OpenCL delegates (`lite/delegates/gpu/common/tasks/`, generated GLSL/SPIR-V).
  Findings: `7f2d8106f5d`, `5874c1424db`, `b38cb7c7a1b`, `557598be323`, `25a06bc503c`.

---

## 5. OpenCL kernels

- **llama.cpp** — `ggml/src/ggml-opencl/kernels/` (295 `.cl`):
  `flash_attn_{f16,f32,f32_f16,f32_q4_0,f32_q8_0,pv_direct,q8_rows,pre_f16,repack}.cl`,
  `gemm_coopk_{q4_0,q4_k,q6_k}_q8_1_dp4a{,_bin_c8}.cl` (cooperative-kernel DP4A),
  `gemm_moe_{q4_0,q4_1,q4_k,q5_0,q5_1,q5_k,q6_k,q8_0}_{f32_ns,mxfp4_q8_1_dp4a}(,_coopmat).cl`,
  `gemm_noshuffle_q4_k_f32{,_coopmat}.cl`, `mul_mat_f16_f32.cl`, `mul_mat_id_utils.cl`,
  `mul_mv_{f16_f16,f16_f32,f32_f32,f16_f32_1row,f16_f32_mrow,f16_f32_l4}.cl`,
  `rms_norm.cl`, `softmax_{f16,f32,4_f16,4_f32}.cl`, `rope.cl`, `get_rows.cl`, `set_rows.cl`,
  `argsort.cl`, `argmax.cl`, `cumsum.cl`, `clamp.cl`, `concat.cl`, `conv2d.cl`,
  `conv2d_f16_f32.cl`, `conv2_dw.cl`, `cpy.cl`, `cvt.cl`, `diag.cl`, `expm1.cl`,
  `fill.cl`, `fwht.cl`, `gelu.cl`, `dsv4_hc*.cl`, `abs.cl`, `add.cl`, `add_id.cl`, `arange.cl`.
  Qualcomm Adreno work is a large share of this backend: A850 coopmat GEMM (`1fb8a2696`), CLC
  coopmat MoE kernels for q4_0…q6_k/mxfp4 (`e6443bd7e`), INT8 binary MoE host wiring
  (`47d6192fc`), **pre-compiled Adreno device binaries fetched at configure time** for
  Windows-on-Snapdragon (`fd24ee26a`), decomposed flash-attention for Adreno (`e1f7593c3`) with
  DP4A INT8 K·Q (`c406f4367`) and GQA-head folding (`7e960f40f`), spec-verify coop-k GEMMs
  (`af5c58347`, `9fa7a33cb`), f32 `MUL_MAT_ID` (`53eb66943`), and per-generation compiler-quirk
  toggles (`d9dae0344`). Bug fixes: bin-FA prefill defects (`d261e49e7`), q4_k mat-vec OOB plus
  strided-cpy/group_norm/bf16-sigmoid issues (`1ae047c92`), GDN QK offsets (`12d47ba2f`).
  Host: `ggml-opencl.cpp`, `cl-program-cache.cpp`, `fa_tune.h` (program cache + tuning).
- **TensorFlow Lite** — `tensorflow/lite/delegates/gpu/cl/kernels/` (OpenCL GPU delegate:
  convolution, depthwise convolution, pooling, elementwise, fully-connected, softmax, transpose,
  with Adreno/Mali/Mali-specific tuning; tasks in `common/tasks/` are lowered to OpenCL C).

---

## 6. Metal / MPS kernels

- **PyTorch** — `aten/src/ATen/native/mps/operations/` (77 `.mm`): `Attention.mm`,
  `Matmul.mm`, `SoftMax.mm`, `RMSNorm.mm`, `Normalization.mm`, `ScaledMM.mm`, `GroupedMM.mm`,
  `Activation.mm`/`ActivationKernel.mm`, `BinaryKernel.mm`, `BinaryOps.mm`, `UnaryKernel.mm`,
  `PointwiseOps.mm`, `Quantized.mm`, `FusedAdamKernel.mm`, `FusedAdamWKernel.mm`,
  `FusedAdam{,W}AmsgradKernel.mm`, `FusedSgdKernel.mm`, `ReduceOps.mm`, `Sort.mm`,
  `ScanKernel.mm`, `Convolution.mm`, `ConvolutionHeuristics.cpp`, `Pooling.mm`, `UpSample.mm`,
  `GridSampler.mm`, `Dropout.mm`, `Embedding.mm`, `EmbeddingBag.mm`, `LU.mm`, `Eig.mm`,
  `Eigh.mm`, `QR.mm`, `SVD.mm`, `HistogramKernel.mm`, `Indexing.mm`, `SegmentReduce.mm`,
  `GemmHeuristics.cpp`, `Blas.mm`, `Bucketization.mm`, `ScanKernel.h`; Inductor Metal codegen in
  `torch/_inductor/runtime/` (`MPS`/Metal shader backend).
  Findings: Metal SDPA as mem-efficient backend (`pytorch 83e3e8add0d`), wide-head SDPA
  (`a3968f4da62`), register-resident softmax (`2f8ab2eccb7`), MPP NVFP4 grouped MM
  (`fe7ad294b19`).
- **llama.cpp** — `ggml/src/ggml-metal/kernels/` (39 `.metal`): `fa_common.metal`,
  `fa_f16/f32/q4_0/q4_1/q5_0/q5_1/q8_0.metal`, `fa_tensor.metal`, `fa_aux.metal`,
  `fa_vec_{common,f16,f32,q4_0,q4_1,q5_0,q5_1,q8_0}.metal`, `mul_mm.metal`,
  `mul_mm_tensor.metal`, `mul_mv.metal`, `mul_mv_mma.metal`, `norm.metal`, `rope.metal`,
  `softmax.metal`, `quantize.metal`, `reduce.metal`, `conv.metal`, `pool.metal`,
  `gated_delta_net.metal`, `wkv.metal`, `ssm.metal`, `solve_tri.metal`, `argsort.metal`,
  `binbcast.metal`, `upscale.metal`, `tri.metal`, `misc.metal`; graph builder in
  `ggml-metal-ops.cpp`, `ggml-metal-device.m`, `ggml-metal-common.cpp`.
- **TensorFlow Lite** — `tensorflow/lite/delegates/gpu/metal/` (Metal GPU delegate kernels:
  convolution, depthwise convolution, pooling, elementwise, softmax; `kernels/*.mm`).
- **DeepSpeed** — `csrc/mps/` + `op_builder/mps/` (Apple-Silicon Adam/offload; MPS workflow
  `deepspeed b9896d054`, ZeRO 1-3 on MPS `64fcec6ba`).

---

## 7. DirectML kernels

- `directml/Libraries/DirectMLX.h` — header-only C++ operator DSL (kernels as DML operators).
- `directml/DxDispatch/` — device/queue/buffer abstraction (custom cache-coherent UMA heaps,
  heap-selection work; findings `6a5919cec`, `8baf9fd3c`, `1c6427aa6`, `ac9f01c2c`).
- `directml/Python/` — Python bindings, vendored `gpgmm` allocator and `pybind11`.
- `directml/Samples/` — operator/shader-level samples: `HelloDirectML`, `DirectML_ESRGAN`,
  `DirectMLSuperResolution`, `DirectMLNpuInference`, `yolov4` (NPU / Generic-ML paths).
- `directml/PyTorch/`, `directml/TensorFlow/` — DirectML-backed torch (`torch_directml`) and TF
  integration (operator kernels executed on D3D12 compute).
- Actual operator kernels (conv, matmul, normalization, quantized ops) are emitted by the
  closed-source `DirectML.dll` compiler as DML graphs/metacommands; recorded work:
  `IDMLDevice1::CompileGraph` (`61a1a5085`), serialized graph flatbuffer (`32e3d1295`),
  `ConvolutionInteger`/`QuantizedLinearConvolution` (`d1bb24b31`), MVN2+Dequantize
  (`4d65cad0b`), int4 (`68d3ab6cb`), metacommand probe filtering (`1c3ade672`).

---

## 8. Triton kernels

- **Triton** — `python/triton_kernels/triton_kernels/`: `matmul.py`, `reduce.py`, `topk.py`,
  `swiglu.py`, `compaction.py`, `numerics.py`, `distributed.py`, `tensor.py`, `specialize.py`,
  `target_info.py`, `roofline.py`, `fpsan.py`, `proton_opts.py`, `meta.py` + per-target
  `*_details/` dirs; backends `third_party/nvidia/`, `third_party/amd/`, `third_party/proton/`.
- **xFormers** — `xformers/ops/_triton/`: `rmsnorm_kernels.py`, `rope_padded_kernels.py`,
  `tiled_matmul_kernels.py`, `k_index_select_cat.py`, `k_scaled_index_add.py`; the
  `triton_splitk` memory-efficient attention kernel is the AMD/portable path
  (`xformers 08d670ad`, `89d3014f`, `14f0a4fc`, `13be5b51`).
- **vLLM** — `vllm/kernels/triton/` (`activation.py`, `fused_pre_fc_norms.py`,
  `fused_sigmoid_gate_mul.py`, `qkv_padded_fp8_quant.py`), `vllm/kernels/{helion,oink_ops.py}`,
  `vllm/v1/attention/backends/` Triton backends, `requirements/{cpu,xpu}.txt` pin `triton-cpu`
  and `triton==3.9.0+xpu`.
- **SGLang** — `python/sglang/srt/layers/attention/triton_backend.py`,
  `triton_backend_hip.py`, `triton_draft_hip.py`, `aiter_triton_mla.py`,
  `python/sglang/srt/layers/quantization/triton_*`, `sgl-kernel` Triton fallbacks.
- **JAX** — `jax/_src/pallas/triton/` and `jax/experimental/pallas/ops/gpu/` (Pallas→Triton
  lowering), `jax/experimental/pallas/triton.py`.
- **PyTorch Inductor** — Triton templates in `torch/_inductor/codegen/triton.py` and
  `torch/_inductor/kernel/` (mm, attention, softmax, reduction templates) +
  `torch/_inductor/template_heuristics/`.
- **TensorFlow/XLA** — `tensorflow/third_party/xla/xla/backends/gpu/codegen/triton/` and
  `autotuner/triton/`, with `third_party/triton/intel_xpu/` for XPU (findings `211fc6c652e`,
  `a48285a5614`, `ff4121e6acc`, `b35aeaca374`, `34eafdbbca2`).

---

## 9. CPU / SIMD kernels (AVX, AMX, NEON/SME, RVV, VSX, VXE)

- **PyTorch** — `aten/src/ATen/native/cpu/` (64 `.cpp`: `SoftMaxKernel.cpp`, `UnaryOpsKernel.cpp`,
  `BinaryOpsKernel.cpp`, `ReduceOpsKernel.cpp`, `ReduceAllOpsKernel.cpp`,
  `layer_norm_kernel.cpp`, `group_norm_kernel.cpp`, `batch_norm_kernel.cpp`,
  `GridSamplerKernel.cpp`, `SortingKernel.cpp`, `Activation.cpp`, `AvgPoolKernel.cpp`,
  `RenormKernel.cpp`, `WeightNormKernel.cpp`, `SpmmReduceKernel.cpp`, …)
  with `aten/src/ATen/cpu/vec/` (`vec.h`, `vec128/`, `vec256/`, `vec512/`, `sve/`,
  `functional*.h` providing `Vectorized<T>` AVX2/AVX512/NEON/SVE kernels); oneDNN via
  `third_party/ideep` (default on AArch64, `pytorch c38c89461d5`), XNNPACK + KleidiAI
  (`pytorch 684e6b28d52`), `third_party/fbgemm`, `pocketfft`, `sleef`, `cpuinfo`, `eigen`.
- **llama.cpp** — `ggml/src/ggml-cpu/`: `vec.cpp`, `ops.cpp`, `unary-ops.cpp`,
  `binary-ops.cpp`, `traits.cpp`, `repack.cpp`, `hbm.cpp` (HBM via memkind),
  `amx/{amx.cpp,mmq.cpp}` (AMX INT4/INT8 matmul), `aarch64/`, `x86/`, `spacemit/`,
  `arch/*.h`, plus `ggml-blas/`, `ggml-rpc/`, `ggml-hrx/` (experimental `.loom` kernel DSL, 46 files incl. `kernels/matmul/lib/mm_core.loom`).
- **vLLM** — `csrc/cpu/`: `cpu_attn.cpp` + `cpu_attn_{amx,amx_fp8,fp8,neon,neon_bfmmla,rvv,vsx,vxe,vec,vec16}.hpp`
  (per-ISA attention, dispatch generated by `generate_cpu_attn_dispatch.py`),
  `cpu_fused_moe.cpp`, `cpu_fused_moe_int8.cpp`, `dynamic_4bit_int_moe_cpu.cpp`,
  `cpu_wna16.cpp`, `dnnl_kernels.cpp`, `fp8_quant.cpp`, `layernorm.cpp`,
  `activation_lut_bf16.cpp`, `mamba_cpu.cpp`, `mla_decode.cpp`, `sampling_kernels.cpp`,
  `topk_topp_sampler.cpp`, `sgl-kernels/`, `micro_gemm/`, `shm.cpp`; platforms `cpu.py`,
  `zen_cpu.py`.
- **SGLang** — AMX CPU kernels via `python/sglang/srt/layers/amx_utils.py` + CPU quantization
  paths; Intel CPU recipe (`sglang 36dfb751a1` L2 dequant cache for INT4 GEMM/MoE).
- **DeepSpeed** — `csrc/cpu/` (CPU Adam/AdamW SIMD kernels), `op_builder/cpu/`,
  `csrc/pin_memory/` (pinned host memory), `accelerator/` (cuda/rocm/xpu/npu/hpu/mlu/cpu
  abstraction).
- **IBM zDNN** — `llama-cpp/ggml/src/ggml-zdnn/`: `mmf.cpp`, `mmq.cpp`, `fattn.cpp`,
  `quantize.cpp`, `scratch.cpp`, `utils.cpp`.
- **Qualcomm Hexagon** — `ggml/src/ggml-hexagon/htp/`: prepared-op graph lowering
  (`htp-drv.cpp`, `htp-fusion.cpp`, `htp-kparams.cpp` and the prepared-op library in `htp/`:
  `allreduce-ops.c`, `argsort-ops.c`, `binary-ops.c`, `concat-ops.c`, `conv2d-ops.c`,
  `cpy-ops.c`, `cumsum-ops.c`, `diag-ops.c`, `dma-copy.h`, `dma-pipeline.h`).
- **Arm Ethos-U** — `ggml/src/ggml-et/et-kernels/src/`: `block_ops.h`, `clamp_f32.c`,
  `concat_f32.c`, `cont_f16.c`/`cont_f32.c`, `conv_2d_f32_me.c`, `cpy_f32_f16.c`,
  `cumsum_f32.c`, `diag_f32.c`, `el_map_f32.c`, `fill_f32.c`, `flash_attn_ext_f16_me.c`,
  `flash_attn_ext_f32.c`, `gated_delta_net_f32.c`, `get_rows_f32.c`, plus `crt.S`,
  `block_ops.h` and the host side `ggml-et-kernels.cpp/.h`, `ggml-et-memops.cpp`,
  `ggml-et-common.h`, `ggml-et-cpu-compare.cpp`.

### AMX (Intel Advanced Matrix Extensions)

- `llama-cpp/ggml/src/ggml-cpu/amx/` (`amx.cpp`, `mmq.cpp`) — AMX tile-based quantized matmul.
- `vllm/csrc/cpu/cpu_attn_amx.hpp`, `cpu_attn_amx_fp8.hpp` — attention on AMX, plus a native
  **AMX-FP8 attention** implementation for Diamond Rapids (`1c344ed41e`), an **AMX-only MLA**
  backend for DeepSeek V2/V3/R1 (`e4d61d0d22`), fused GDN on AMX (`b4601ad43f`) with FP16/BF16
  persisted GDN state (`c6c33f2b1f`), and fixes for FP8 underflow (`93de77c5ed`) and >2-D
  activation flattening in the AMX INT8 W8A8 linear path (`42472f9903`).
- `sglang`: MXFP4 GEMM kernels on Intel AMX for the GPT-OSS family (`af62bd9486`), explicit
  AVX512+AMX instruction-set enablement in the CPU build (`512bfbb1e1`), AMX GQA
  extend-attention fix (`5147de26e4`), AMX support for auto-round quantization (`fad376d3ee`),
  AMX optimizations for CPU diffusion (`177c048c68`, later reverted by `5ce5e1ee3e`).
- `llama-cpp`: AMX moved out of a standalone backend into `ggml-cpu/amx/` (`7cc2d2c88`), then
  batched support and fixes (`4e76d24f2`), tile-level optimization (`37a77fb05`) and an
  unaligned-access fix (`a23b9bdbd`).
- `pytorch` Inductor CPU: AMX micro-kernels for INT4 weight-only GEMM templates
  (`b6f84b3b0fe`, `b247e5db33d`), VNNI weight packing folded into the AMX GEMM kernel
  (`2fb9416e6fe`), int8 weight-only AMX micro-kernel fixes (`e77ca199997`, `5a1954eb938`), a
  qlinear-cache FP8 fix on non-AMX x86 (`4e8b22790fc`), and FA3-on-CPU overlapping AMX GEMM
  with AVX softmax (`96afbf4f37a`).
- `sycl-compiler` MLIR x86: AMX loop-carried accumulation fix (`04aa80ac79`), bail-out on
  accumulation without a result write (`1ff1fd5c5c`), tile-reload fix in FastPreTileConfig
  (`e400d7417a`), declared memory effects for AMX intrinsics (`07dc9622d3`), AMX nano-kernel
  lowering patterns (`739a430642`, `7b8d7c9d68`), ISE062 intrinsic updates (`e821909b63`) and
  removal of AMX-TF32 to match the silicon (`5bca42d7d7`).
- `sglang/python/sglang/srt/layers/amx_utils.py`, `attention/intel_amx_backend.py`.
- `sycl-compiler/mlir/` — AMX / Joint-Matrix lowering, VNNI operand fixes (`9a9abb8b32`),
  TF32 removal (`c3c5d6383b`), FP8/FP4 Joint Matrix on Crescent Island (`93d48619f1`).
- `pytorch` CPU path via oneDNN AMX kernels (oneDNN 3.14 bumps `0b49d6b1735`, `8b0cb9dde60`).

---

## 10. TPU / NPU / HPU / Neuron / MUSA kernels

- **JAX/XLA TPU** — `jax/experimental/pallas/ops/tpu/`: `flash_attention.py`, `matmul.py`,
  `all_gather.py`, `paged_attention/`, `ragged_paged_attention/`, `splash_attention/`,
  `megablox/`, `random/`, `example_kernel.py`; SparseCore support in
  `jax/experimental/pallas/tpu_sc.py` + `jax/_src/pallas/mosaic/` (and the closed `libtpu` runtime).
- **vLLM TPU** — `vllm/vllm/platforms/tpu.py` delegating to `tpu_inference` + `nixl`
  (`vllm e7596371a4`, `ba1fcd84a7`, `484e22bc18`, `af6e19f50f`).
- **Ascend NPU** — `llama-cpp/ggml/src/ggml-cann/` (`aclnn_ops.cpp`, `acl_tensor.cpp`,
  `ggml-cann.cpp` — ACLNN graph calls instead of hand kernels); DeepSpeed fused NPU ops
  (`deepspeed 2b14a066b`, `f7a717775`, graph ops `478228b64`, pinned CANN memory `0ca14e831`);
  SGLang NPU backends (`sglang 51b06ff44f`, `043438926d`); `torch_npu` used by Transformers.
- **Habana Gaudi (HPU)** — `deepspeed/op_builder/hpu/` (+ `op_builder/{cpu,xpu,npu,klxpu,mlu,supa}/`),
  `deepspeed/csrc/`; TGI Gaudi
  backend (`tgi/server/` HPU path, `24c2bff6` GIDX GPTQ, `ebb26f0c` MLA+EP, `83947767` perf).
- **AWS Neuron** — Transformers Neuron static-shape compile (`transformers 26754696fd`);
  Diffusers Neuron TP + TorchNeuron (`7d2e86a85`, `40e551a43`, `411398432`); TGI
  `optimum-neuron` bumps (`8801ba12`, `238fbd4d`, `79183d16`).
- **Moore Threads MUSA** — `llama-cpp/ggml/src/ggml-musa/` (`mudnn.cu`/`mudnn.cuh`:
  cuDNN→muDNN shim built by the MUSA toolchain); SGLang MUSA FA3 + portable breakable-graph
  capture status + iGPU host-memory accounting (`724e23c951`, `a863ea5e20`, `0580e941ef`,
  `cd8ed1bb55`, `d08d15985b`).
- **Intel NPU / OpenVINO** — `llama-cpp/ggml/src/ggml-openvino/` (`ggml-openvino.cpp`,
  `ggml-quants.cpp`, `ggml-decoder.cpp`, `model-cache.cpp`, `device/`): graph-level inference on
  CPU/GPU/NPU through OpenVINO instead of hand kernels; Transformers OpenVINO exporter fusing
  attention/RoPE/KV cache (`transformers 72b487d158`).

---

## Cross-backend comparison of equivalent kernels

### A. llama.cpp op coverage per backend

Generated by matching kernel file names in each backend directory
(`ggml/src/ggml-<backend>/`); ● = dedicated kernel file exists, — = none at that name
(CPU/BLAS fuse many ops into `ops.cpp`/`vec.cpp`).

| Kernel family | CUDA | Vulkan | OpenCL | Metal | SYCL | WebGPU | CPU | Hexagon | Ethos-U | zDNN | OpenVINO |
|---|---|---|---|---|---|---|---|---|---|---|---|
| matmul (GEMM) | ● | ● | ● | ● | ● | ● | ● | — | ● | ● | ● |
| matvec (quantized) | ● | ● | ● | ● | ● | ● | — | — | — | — | — |
| flash attention | ● | ● | ● | ● | ● | ● | — | — | ● | ● | ● |
| softmax | ● | ● | ● | ● | ● | ● | ●(vec) | ● | ● | — | ● |
| rms/layer norm | ● | ● | ● | ● | ● | ● | ●(ops) | ● | ● | — | ● |
| rope / pos-enc | ● | ● | ● | ● | ● | ● | ●(ops) | ● | ● | — | ● |
| get_rows / embedding | ● | ● | ● | ● | ● | ● | ●(ops) | ● | ● | — | ● |
| dequantize | ● | ● | ● | — | ● | ● | ●(quants.h) | — | — | ● | ● |
| quantize | ● | ● | ● | ● | ● | ● | ● | ● | ● | ● | ● |
| argmax/argsort/topk | ● | ● | ● | ● | ● | ● | ●(ops) | ● | — | — | ● |
| cumsum | ● | ● | ● | — | ● | ● | — | ● | ● | — | ● |
| conv | ● | ● | ● | ● | ● | ● | ●(ops) | ● | ● | — | ● |
| pool | ● | ● | — | ● | ● | ● | ●(ops) | ● | — | — | ● |
| im2col / col2im | ● | ● | ● | — | ● | ● | ●(ops) | ● | ● | — | ● |
| MoE / topk-moe | ● | ● | ● | — | ● | — | — | — | — | — | ● |
| linear attn (GDN/wkv/ssm/GLA) | ● | ● | ● | ● | ● | ● | — | — | ● | — | ● |
| allreduce / comm | ● | — | — | — | — | — | — | ● | — | — | — |
| optimizer step | ● | ● | — | — | ● | — | — | — | — | — | — |

Counts: CUDA 309, Vulkan 206, OpenCL 295, Metal 39, SYCL 179, WebGPU 60, CPU 51, Hexagon 144,
OpenVINO 109, Ethos-U 67, zDNN 14, CANN 6, MUSA 2 files.

### B. Flash attention, one kernel many ways

| Backend | Kernel | Strategy |
|---|---|---|
| CUDA SM80 | `flash-attention/csrc/flash_attn/src/flash_fwd_hdim128_fp16_sm80.cu` | mma.sync + cp.async, per-hdim template |
| CUDA Hopper | CUTLASS `88_hopper_fmha`, `flash-attention/hopper/` | TMA + warp specialization, `setmaxnreg` |
| CUDA Blackwell | CUTLASS `77_blackwell_fmha`, FA4 `flash_attn/cute/`, DeepGEMM paged sparse MQA | tcgen05 UMMA + TMEM, 2-CTA clusters, FP8/MXFP8 |
| ROCm CDNA | PyTorch CK `6936fc21ec2` (gfx942 BM64/D128 FMHA), vLLM `octave_prefill_cdna.cu` | MFMA tiles, LSE-optional inference |
| ROCm RDNA3/4 | vLLM `rdna_prefill_attn.cu`, `octave_decode_wmma_rdna3.cu`, `q_gemm_rdna3_wmma.cu` | WMMA tiles + tuned batch configs |
| SYCL (llama.cpp) | `ggml-sycl/fattn-{tile,dpas,mkl,onednn,sparse}.cpp` | DPAS vs oneDNN vs tiled fallback per arch |
| SYCL (CUTLASS port) | `sycl-tla/examples/06_bmg_flash_attention` | CuTe-style Xe copy/MMA atoms, LSE output |
| Vulkan | `flash_attn{,_cm1,_cm2,_prefill,_decode_phase_1/2}.comp` | cooperative-matrix tiles + split-K reduce |
| OpenCL | `flash_attn_f32_q8_0.cl`, `flash_attn_pv_direct.cl` | DP4A/coop-mat with in-kernel dequant |
| Metal | `ggml-metal/kernels/fa_{f16,f32,q4_0,q8_0,tensor}.metal` | simdgroup_matrix, MPP tensor ops |
| WebGPU | `ggml-webgpu/*.wgsl` templates | workgroup tiles, subgroup-limited matmul |
| Triton | xFormers `triton_splitk`, SGLang `aiter_triton_mla.py`, JAX Pallas `flash_attention.py` | split-K over KV pages; portable NVIDIA/AMD/CPU/TPU |
| MUSA | SGLang MUSA FA3 backend (`724e23c951`) | FA3 port to the MUSA compiler |
| NPU | `ggml-cann/aclnn_ops.cpp` | delegates to Huawei ACLNN fused attention op |
| Gaudi | TGI/DeepSpeed HPU attention | Habana fused ops |

### C. Quantized GEMM / matvec equivalence

| Op | CUDA | ROCm | SYCL | Vulkan | OpenCL | Metal | CPU |
|---|---|---|---|---|---|---|---|
| Q4_K mat-vec | `ggml-cuda/mmvq.cu` | same source, hipcc | `ggml-sycl/mmvq.cpp` | `mul_mat_vec_q4_k.comp` | `mul_mat_vec*.cl` | `mul_mv.metal` | `vec.cpp` + `amx/mmq.cpp` |
| Q4_K matmul | `ggml-cuda/mmq.cu` | `GGML_HIP_MMQ_MFMA` | `mmq.cpp` (DPAS) | `mul_mmq*.comp` | `gemm_coopk_q4_k_q8_1_dp4a.cl` | `mul_mm.metal` | AMX INT4 (`cpu_attn_amx`) |
| FP8/FP4 GEMM | DeepGEMM SM90/SM100, CUTLASS `72/81`, vLLM `fp8` | AITER FlyDSL/tilelang, `mxfp4_w4a8_gemv_rdna3.cu` | `sycl-tla/08,09,50,51` | `mul_mmq` FP8 + `dequant_{f8_e4m3,mxfp4,nvfp4}` | `gemm_moe_mxfp4_f32*.cl` | MPP NVFP4 (`pytorch fe7ad294b19`) | `csrc/cpu/fp8_quant.cpp`, `cpu_attn_amx_fp8.hpp` |
| Grouped/MoE GEMM | `vllm/csrc/moe/`, CUTLASS `75/92` | `moe_q_gemm_rdna3.cu`, PyTorch `be6edbd6b5c` | `sycl-tla/04,09,10,12` | `mul_mm_id*.comp` | `gemm_moe_*` | `mul_mm_tensor.metal` | `cpu_fused_moe_int8.cpp` |

### D. Graph capture / replay (CUDA-graph analogs)

| Concept | CUDA | ROCm/HIP | SYCL / Level Zero | DirectML |
|---|---|---|---|---|
| Capture API | `cudaStreamBeginCapture` — PyTorch `CUDAGraph`/AOTI (`84d2ed18688`), vLLM/SGLang graph modes | `hipStreamBeginCapture` — `GGML_HIP_GRAPHS`, PyTorch priority fix (`747a7b004a0`), SGLang HIP monokernel capture (`91ba4d8d10`), vLLM XPU graph mode (`d51a514711`) | UR/L0 command-graph record & replay (`sycl-compiler 51b7323ddc`, `74eda9c0f2`), PDL spec (`862a847e07`) | `IDMLDevice1::CompileGraph` (`61a1a5085`), serialized graph (`32e3d1295`) |
| Breakable / partial | vLLM breakable graphs (`56a7bf43c4`), SGLang breakable CUDA graphs (`21ef22b439`), encoder graphs (`f8b29fab41`) | same code paths on HIP, MUSA portable capture status (`0580e941ef`) | graph capture + IPC memory tests (`dd3407a1d8`) | graph segmentation in the DML compiler |
| Replay correctness | GC during capture (`pytorch df5fb4949fa`, `triton 758c62f228`, `transformers dd623c8cf7`), stale scratch (`sglang b7df0693ff`) | PIECEWISE misbake (`vllm e2c96445a5`), DeepGEMM split barriers (`5081f85`) | host-accessor deadlock on graph lock (`f846338217`) | command-allocator reset race (`0cc4cf407`) |

### E. Unified / pinned / host-device memory analogs

| Purpose | CUDA | ROCm | SYCL / oneAPI | D3D12 / DirectML | Other |
|---|---|---|---|---|---|
| Pinned host memory | `cudaMallocHost` — `CachingHostAllocator` thread-routed pools (`8d5a3010668`), activation-offload pinned pool (`f8b4a0feb49`), snapshot support (`ae73b74c6f8`) | `hipHostMalloc` (shared code) + MI300 `TestCudaMallocAsync` enable (`3a1923c974e`) | XPU `pin_memory`/`unpin_memory` (`pytorch 5d781579b3d`), pinned `from_blob` fix (`78e5a04f4e8`) | upload heaps + cache-coherent UMA direct mapping (`6a5919cec`) | DeepSpeed Level Zero `ext_memmap` (`deepspeed 36b2ab3b2`), CANN pinned registration (`0ca14e831`) |
| Managed / unified | `cudaMallocManaged` + `cudaMemAdvise` (CUDA-13 DSA fix `f567f4fbfce`) | same via HIP | USM: address-range handle (`9cb6520984`), handler counterparts (`7ef4d465d8`), free-after-use fix (`625f560df1`), KHR props (`deba765ba2`) | UMA residency manager (`8baf9fd3c`) | TFLite Vulkan memory objects (`25a06bc503c`), MUSA iGPU host-memory accounting (`cd8ed1bb55`) |
| Stream-ordered alloc | `cudaMallocAsync` + `MemPool` (`414cd196993`, `230caf91223`, `7d9e4d8d948`) | `hipMallocAsync` | async alloc fast paths (`95ed219971`, `763da34694`, `16fff99e15`) | gpgmm (`8baf9fd3c`) | vLLM `cumem_allocator.cpp`, PyTorch symm_mem VMM rollback (`16fc997b240`) |
| Cross-device export | IPC handles, NVSHMEM (`sglang nvshmem4py-cu13`) | `hipMemImportFromShareableHandle` fd form (`f2a2d5338c8`, `205e1e1fca6`) | UR/L0 memory export (`a7ff6c730f`) | NT handle / DXGI sharing | RCCL DMABUF (`9a443f3`, `3d4813d`), TF ROCm exportable VMM (`033acd43118`), DeepEP cuMem cross-process (`9249c25`) |

### F. Collectives, kernel-for-kernel

| Kernel | NCCL (CUDA) | RCCL (ROCm) | Difference |
|---|---|---|---|
| Low-latency LL | `nccl/src/device/prims_ll.h` | `rccl/src/device/prims_ll.h` | shared lineage; RCCL adds Navi4 LL enablement/tuning (`9545ae0`) |
| LL128 | `prims_ll128.h` | `prims_ll128.h` | NCCL tunes LL128 perf (`22ee0247`); AMD gates on 128B atomicity |
| Simple | `prims_simple.h` | `prims_simple.h` | identical structure |
| AllToAll | `all_gather_v.h` + sendrecv | `alltoall_gda.h`, `alltoall_pivot.h` | AMD adds GPUDirect-Async (rocSHMEM) and pivot variants (`27648b0`) |
| Algorithm-driven | NCCL `general/`; MSCCL `msccl_interpreter.h` (XML/MSCCLang) | `msccl_kernel_impl.h`, `src/msccl.cc` (RCCL's MSCCL++) | MSCCL is a CUDA/NCCL custom-algorithm runtime; RCCL ships the separate mscclpp implementation on ROCm |
| Symmetric windows | `src/device/symmetric/`, `src/sym_kernels.cc`, `src/mnnvl.cc` | `src/device/symmetric/`, `src/sym_kernels.cc` | RCCL adds AINIC (`9f4651f`) and amd-smi topology (`cd745b1`) |
| EP dispatch | DeepEP NVLink/IBGDA (`csrc/kernels/`) | MoRI / MoRI-IO (`pytorch fd770cc55b3`, `vllm 356cac99ce`) | device-initiated transport on both, different NIC APIs |

---

## Notes on equivalence

- **What "kernel location" means here.** Paths are grouped by *origin*: source files that exist in
  the clone (`aten/src/ATen/native/…`, `ggml/src/ggml-*/…`, `csrc/…`, `src/device/…`), versus
  dependencies declared by the build but shipped by their own repository — `third_party/*`
  submodules (PyTorch's CUTLASS / Composable Kernel / AITER / XNNPACK / fbgemm / ideep,
  xFormers' `third_party/cutlass`, FlashAttention's `csrc/{cutlass,composable_kernel}` and
  `third_party/aiter`, MegaKernels' `ThunderKittens`, DeepGEMM's `third-party/cutlass` +
  `third-party/deep_jit`, RCCL's `ext-src/{rocSHMEM,mscclpp}`, DirectML's `Python/gpgmm`). The
  submodules were **not** checked out for this analysis, so kernel *names* for those come from the
  parent repo's build files and commit messages, while the rest is read from the files themselves.
- **Shared-source backends dominate.** llama.cpp's ROCm backend has no kernels of its own —
  `ggml/src/ggml-hip/` is just a CMakeLists that recompiles the 309 CUDA files with hipcc, so
  "equivalent kernels" there differ by instruction mapping (WGMMA→MFMA, `cp.async`→buffer
  global load, warp→wavefront) rather than by file. PyTorch's `native/hip/` mixes hipified CUDA
  with CK `.hip` kernels.
- **Triton is the portable middle layer.** AMD (`third_party/amd`), Intel XPU
  (`triton==3.9.0+xpu`) and CPU (`triton-cpu` wheels) obtain kernels from the same Python
  sources; the AMD-specific findings in §2/§8 show where separate lowering is still required
  (TDM copies, LDS layouts, WMMA, CDNA5 partitioning, `libdevice.ffs`).
- **Non-CUDA projects feed CUDA concepts back.** `sycl-compiler` documents programmatic
  dependent launch (`862a847e07`) — the SYCL analog of CUDA graph/PDL behaviour — while
  `cuda-tile` and ThunderKittens push tile/`tcgen05` abstractions (Rubin/Blackwell) that other
  backends then re-implement (`thunderkittens f6e16dcc`, `cutlass 121_rubin_*`).

## Backend coverage gaps & how to fill them

Gaps are cells where a backend has **no dedicated kernel** (`—`) or only delegates to a vendor runtime, read from the [Master comparison](#master-comparison--kernel-families--backends) table above and section A below. CUDA is the reference — it carries every family; everything else is measured against it.

### Gap summary by backend (vs CUDA reference)

| Backend | Missing / weak families | Why it matters |
|---|---|---|
| **zDNN** (IBM z, 14 files) | quantized matvec, softmax, rms/layer norm, rope, get_rows, topk/argmax, cumsum, conv, pool, im2col, MoE, linear attention, allreduce, optimizer step — only GEMM, flash attention, dequantize and quantize present | IBM Z inference currently falls back to CPU for most work; a dedicated path would unlock low-latency z-arch serving. |
| **Hexagon** (Qualcomm HTP) | GEMM, quantized matvec, flash attention, dequantize, MoE, linear attention | Qualcomm NPU/HTP is the main mobile accelerator; missing families force CPU fallback for those ops. |
| **Ethos-U** (Arm) | quantized matvec, dequantize, topk/argmax, pool, MoE | Arm microcontrollers need these to run full inference graphs without a host round-trip. |
| **Metal / MPS** | dequantize, cumsum, im2col, MoE | Apple Silicon is the main non-NVIDIA GPU; missing families push work back to CPU or vendor paths. |
| **CPU / AMX** (llama.cpp lens) | quantized matvec, flash attention, MoE, linear attention | llama.cpp's CPU path lacks these even though vLLM/SGLang ship dedicated AMX kernels — a gap between the two stacks. |
| **WebGPU** | MoE, allreduce, optimizer step (otherwise fairly complete) | WebGPU is otherwise well-covered; only distributed and training ops are missing. |
| **OpenCL** | pool, allreduce, optimizer step | OpenCL has no dedicated pooling/collective/optimizer kernels in these clones. |
| **Vulkan** | allreduce (otherwise very complete) | Only collectives is missing — everything else is covered by the 206 shaders. |
| **MUSA** (Moore Threads) | linear attention, collectives, optimizer step; mostly delegates to muDNN | MUSA ships only `mudnn.cu` + a few SGLang kernels; most work goes through the cuDNN→muDNN shim. |
| **NPU / CANN** (Huawei) | no dedicated kernels for many families — everything is an ACLNN graph call | NPU inference delegates to the vendor runtime rather than hand-written kernels. |

### How gaps can be filled

Two complementary paths: **substitution** (reuse an existing kernel or vendor runtime) and **AI-assisted authoring** (adapt a reference kernel, or write one from scratch with LLM help). For each gap below, both are sketched.

#### 1. Collectives / allreduce — only CUDA & Hexagon have dedicated kernels
- Substitution: reuse the NCCL→RCCL shared lineage for ROCm; for other backends substitute a vendor collective (oneCCL for Intel, HCCL via CANN for Huawei, XLA `all_gather.py` / Gloo / MPI for CPU) or fall back to host-side Gloo/shm.
- AI: adapt an NCCL protocol kernel (LL / LL128 / Simple) into the target backend's ISA — an LLM can translate the reference given the op spec; or write a new allreduce for WebGPU using subgroup operations from scratch.

#### 2. Optimizer step — only CUDA, Vulkan & SYCL have dedicated kernels
- Substitution: use vendor optimizer kernels (oneDNN / cuDNN equivalent) or CPU Adam/AdamW; llama.cpp has `opt_step` only for CUDA/Vulkan/SYCL — substitute with a generic elementwise loop in the target backend's runtime.
- AI: adapt ggml's `opt-step-adamw.cu` to another backend (e.g. Metal MSL or WebGPU WGSL); LLMs are good at this translation given the reference kernel + op spec.

#### 3. MoE / grouped GEMM — absent from Metal, WebGPU, CPU(llama.cpp), Hexagon, Ethos-U & zDNN
- Substitution: use a vendor runtime's grouped GEMM (oneDNN, cuBLASLt/MIOpen equivalent) or fall back to per-expert dense GEMM; for llama.cpp substitute with the indexed `mul_mm` path in Metal/WebGPU.
- AI: adapt vLLM's `moe_wna16.cu` / CUTLASS grouped kernels to another backend, or write a new MoE kernel for WebGPU using subgroup ops — an LLM can generate this from the op spec + reference implementation.

#### 4. Quantized matvec — missing on CPU/Hexagon/Ethos-U/zDNN (llama.cpp lens)
- Substitution: use an existing dequant+GEMM path; for CPU substitute with oneDNN or AMX INT8 kernels; for zDNN fall back to the generic CPU vec path.
- AI: adapt ggml's `mmvq.cu` (or Vulkan `mul_mat_vec*.comp`) to another backend — an LLM can translate these given the reference + op spec.

#### 5. Flash attention on non-GPU accelerators — missing in CPU & Hexagon (llama.cpp lens)
- Substitution: use a vendor runtime's flash attention (oneDNN, cuDNN equivalent) or fall back to tiled softmax+matmul; for CPU substitute with the existing AMX path (`cpu_attn_amx.hpp`) — this is more an "extend" than a gap.
- AI: adapt FA2/FA3 kernels to another backend's ISA, or write new flash attention for WebGPU using subgroup operations.

#### 6. Linear attention (GDN / SSM / WKV / GLA) — missing in CPU & zDNN (llama.cpp lens)
- Substitution: use a vendor runtime or fall back to the generic path; llama.cpp has GDN only for CUDA/Vulkan/OpenCL/Metal/SYCL/WebGPU — substitute with the generic path elsewhere.
- AI: adapt ggml's `gated_delta_net.cu` to another backend, or write new SSM kernels for WebGPU using subgroup operations.

#### 7. Softmax / norm / rope on zDNN specifically
- Substitution: use the generic CPU vec path (zDNN is a z-arch backend) or vendor runtime.
- AI: adapt CUDA/Vulkan softmax to zDNN's instruction set — an LLM can translate these given the reference + spec.

### Notes on gap severity
- **High impact**: collectives and optimizer step — they gate distributed inference and training, so their absence forces CPU fallback for those ops.
- **Medium impact**: MoE/grouped GEMM and quantized matvec — common in LLM serving; missing them means slower or unsupported paths on the affected backends.
- **Lower impact**: softmax/norm/rope on zDNN, pool/im2col on OpenCL/Ethos-U — these are elementwise/reduction ops that can be substituted cheaply with a generic loop.

### How to verify a gap is real (not just missing in llama.cpp)
The Master comparison table above covers all repos; section A below covers only llama.cpp's per-backend op coverage. A cell marked `—` in the master table means no dedicated kernel was found in any cloned repo for that family/backend — a genuine gap. A `—` in section A alone may mean "not implemented in llama.cpp specifically" while another repo (e.g. vLLM) still ships it.
