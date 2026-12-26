# 6. Metal / MPS kernels [#](#6-metal--mps-kernels)
- **PyTorch** — `aten/src/ATen/native/mps/operations/` (77 `.mm`): `Attention.mm`,
`Matmul.mm`, `SoftMax.mm`, `RMSNorm.mm`, `Normalization.mm`, `ScaledMM.mm`, `GroupedMM.mm`, `Activation.mm`/`ActivationKernel.mm`, `BinaryKernel.mm`, `BinaryOps.mm`, `UnaryKernel.mm`, `PointwiseOps.mm`, `Quantized.mm`, `FusedAdamKernel.mm`, `FusedAdamWKernel.mm`, `FusedAdam{,W}AmsgradKernel.mm`, `FusedSgdKernel.mm`, `ReduceOps.mm`, `Sort.mm`, `ScanKernel.mm`, `Convolution.mm`, `ConvolutionHeuristics.cpp`, `Pooling.mm`, `UpSample.mm`, `GridSampler.mm`, `Dropout.mm`, `Embedding.mm`, `EmbeddingBag.mm`, `LU.mm`, `Eig.mm`, `Eigh.mm`, `QR.mm`, `SVD.mm`, `HistogramKernel.mm`, `Indexing.mm`, `SegmentReduce.mm`, `GemmHeuristics.cpp`, `Blas.mm`, `Bucketization.mm`, `ScanKernel.h`; Inductor Metal codegen in `torch/_inductor/runtime/` (`MPS`/Metal shader backend). Findings: Metal SDPA as mem-efficient backend (`pytorch 83e3e8add0d`), wide-head SDPA (`a3968f4da62`), register-resident softmax (`2f8ab2eccb7`), MPP NVFP4 grouped MM (`fe7ad294b19`).

- **llama.cpp** — `ggml/src/ggml-metal/kernels/` (39 `.metal`): `fa_common.metal`,
`fa_f16/f32/q4_0/q4_1/q5_0/q5_1/q8_0.metal`, `fa_tensor.metal`, `fa_aux.metal`, `fa_vec_{common,f16,f32,q4_0,q4_1,q5_0,q5_1,q8_0}.metal`, `mul_mm.metal`, `mul_mm_tensor.metal`, `mul_mv.metal`, `mul_mv_mma.metal`, `norm.metal`, `rope.metal`, `softmax.metal`, `quantize.metal`, `reduce.metal`, `conv.metal`, `pool.metal`, `gated_delta_net.metal`, `wkv.metal`, `ssm.metal`, `solve_tri.metal`, `argsort.metal`, `binbcast.metal`, `upscale.metal`, `tri.metal`, `misc.metal`; graph builder in `ggml-metal-ops.cpp`, `ggml-metal-device.m`, `ggml-metal-common.cpp`.

- **TensorFlow Lite** — `tensorflow/lite/delegates/gpu/metal/` (Metal GPU delegate kernels:
convolution, depthwise convolution, pooling, elementwise, softmax; `kernels/*.mm`).

- **DeepSpeed** — `csrc/mps/` + `op_builder/mps/` (Apple-Silicon Adam/offload; MPS workflow
`deepspeed b9896d054`, ZeRO 1-3 on MPS `64fcec6ba`).

<hr>
