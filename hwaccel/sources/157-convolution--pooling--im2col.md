# Convolution + pooling + im2col [#](#convolution--pooling--im2col)
Canonical rows: [`kernels.md` § Conv2D / Conv3D](docs/kernels.html), § Pooling, § im2col / col2im. Conv1D/2D/3D, transposed, depthwise, grouped, strided, padded, dilated; pooling; im2col/col2im. Source-present primarily in llama.cpp (CUDA/SYCL/Vulkan/OpenCL/WebGPU); PyTorch/TFLite delegate to vendor (cuDNN/MIOpen/oneDNN).

<a id="conv-1-llamacpp-cuda-conv2d-implicit-gemm--im2col"></a>
## CONV-1. llama.cpp CUDA conv2d (implicit GEMM) + im2col [#](#conv-1-llamacpp-cuda-conv2d-implicit-gemm--im2col)
**Provenance:** llama-cpp @ `713fee7f` · `ggml/src/ggml-cuda/conv2d.cu` L127–L200 (`conv2d_implicit_gemm_f16`, abridged) + L74 (`conv2d_kernel`) + L295 (`conv2d_reduce_split_k`) + `im2col.cu` L7–L60 (`im2col_kernel`, abridged) + L123 (`im2col_3d_kernel`) + `conv2d-dw.cu`/`conv2d-transpose.cu`/`conv3d.cu`/`conv-transpose-1d.cu`/`col2im-1d.cu` (inventory) · license MIT · language CUDA C++ · backend CUDA · status verified-source, abridged.

The conv family: `conv2d_implicit_gemm_f16` (implicit-GEMM conv2d for FP16), `conv2d_kernel` (FP32), `conv2d_reduce_split_k` (split-K reduction), plus depthwise/transposed/3D variants and im2col/col2im. The implicit-GEMM conv routes convolution through the GEMM machinery (the same tiling concepts as §GEMM). The SYCL (`conv2d.cpp`, `conv2d-dw.cpp`, `conv3d.cpp`, `conv2d-transpose.cpp`), Vulkan (`conv2d_mm.comp`, `conv2d_dw.comp`, `conv3d_mm.comp`, `conv_halo.comp`, `im2col.comp`, `col2im_1d.comp`), OpenCL (`conv2d.cl`, `conv2_dw.cl`, `im2col_f32.cl`), and WebGPU (`conv2d.wgsl`, `conv2d_dw.wgsl`, `conv_transpose_1d.wgsl`, `im2col.wgsl`, `col2im_1d.wgsl`) twins complete the set; kernels.md records pooling (`pool1d/pool2d`) under the same backends.

<pre><code><span class="tok-kw">static</span> <span class="tok-kw">__global__</span> <span class="tok-type">void</span> <span class="tok-fn">conv2d_implicit_gemm_f16</span>(<span class="tok-kw">const</span> <span class="tok-type">half</span> <span class="tok-op">*</span> <span class="tok-kw">__restrict__</span> input,
                                                <span class="tok-kw">const</span> <span class="tok-type">half</span> <span class="tok-op">*</span> <span class="tok-kw">__restrict__</span> weight,
                                                <span class="tok-type">float</span> <span class="tok-op">*</span> <span class="tok-kw">__restrict__</span> output,
                                                <span class="tok-kw">const</span> conv_params P,
                                                <span class="tok-kw">const</span> <span class="tok-type">int</span>         split_k,
                                                <span class="tok-kw">const</span> <span class="tok-type">uint3</span>       kw_fd,
                                                <span class="tok-kw">const</span> <span class="tok-type">uint3</span>       kwkh_fd) {
    <span class="tok-kw">using</span> <span class="tok-kw">namespace</span> ggml_cuda_mma;
    <span class="tok-kw">constexpr</span> <span class="tok-type">int</span> warp_size <span class="tok-op">=</span> <span class="tok-fn">ggml_cuda_get_physical_warp_size</span>();
    <span class="tok-kw">constexpr</span> <span class="tok-type">int</span> nthreads  <span class="tok-op">=</span> <span class="tok-num">4</span> <span class="tok-op">*</span> warp_size;
    <span class="tok-kw">constexpr</span> <span class="tok-type">int</span> BM <span class="tok-op">=</span> <span class="tok-num">64</span>, BN <span class="tok-op">=</span> <span class="tok-num">64</span>, BK <span class="tok-op">=</span> <span class="tok-num">64</span>;
    <span class="tok-kw">constexpr</span> <span class="tok-type">int</span> AS <span class="tok-op">=</span> BK <span class="tok-op">/</span> <span class="tok-num">2</span> <span class="tok-op">+</span> <span class="tok-num">4</span>;
    <span class="tok-kw">constexpr</span> <span class="tok-type">int</span> BS <span class="tok-op">=</span> BN <span class="tok-op">/</span> <span class="tok-num">2</span> <span class="tok-op">+</span> <span class="tok-num">4</span>;
    <span class="tok-kw">__shared__</span> <span class="tok-kw">__align__</span>(<span class="tok-num">16</span>) half2 a_s[BM][AS];
    <span class="tok-kw">__shared__</span> <span class="tok-kw">__align__</span>(<span class="tok-num">16</span>) half2 b_s[BK][BS];

    <span class="tok-kw">const</span> <span class="tok-type">int</span> tid <span class="tok-op">=</span> <span class="tok-kw">threadIdx</span>.y <span class="tok-op">*</span> warp_size <span class="tok-op">+</span> <span class="tok-kw">threadIdx</span>.x;
    <span class="tok-kw">const</span> <span class="tok-type">int</span> iw <span class="tok-op">=</span> <span class="tok-type">int</span>(P.IW), ih <span class="tok-op">=</span> <span class="tok-type">int</span>(P.IH), ow <span class="tok-op">=</span> <span class="tok-type">int</span>(P.OW), oh <span class="tok-op">=</span> <span class="tok-type">int</span>(P.OH);
    <span class="tok-kw">const</span> <span class="tok-type">int</span> kw <span class="tok-op">=</span> KW <span class="tok-op">?</span> KW <span class="tok-op">:</span> <span class="tok-type">int</span>(P.KW), kh <span class="tok-op">=</span> KH <span class="tok-op">?</span> KH <span class="tok-op">:</span> <span class="tok-type">int</span>(P.KH);
    <span class="tok-kw">const</span> <span class="tok-type">int</span> ic <span class="tok-op">=</span> <span class="tok-type">int</span>(P.IC), oc <span class="tok-op">=</span> <span class="tok-type">int</span>(P.OC);
    <span class="tok-kw">const</span> <span class="tok-type">int</span> sx <span class="tok-op">=</span> <span class="tok-type">int</span>(P.ST_X), sy <span class="tok-op">=</span> <span class="tok-type">int</span>(P.ST_Y);
    <span class="tok-kw">const</span> <span class="tok-type">int</span> dx <span class="tok-op">=</span> <span class="tok-type">int</span>(P.DL_X), dy <span class="tok-op">=</span> <span class="tok-type">int</span>(P.DL_Y);
    <span class="tok-kw">const</span> <span class="tok-type">int</span> n <span class="tok-op">=</span> <span class="tok-kw">blockIdx</span>.z <span class="tok-op">/</span> split_k, split <span class="tok-op">=</span> <span class="tok-kw">blockIdx</span>.z <span class="tok-op">%</span> split_k;
    <span class="tok-kw">const</span> <span class="tok-type">int</span> m0 <span class="tok-op">=</span> <span class="tok-kw">blockIdx</span>.y <span class="tok-op">*</span> BM, n0 <span class="tok-op">=</span> <span class="tok-kw">blockIdx</span>.x <span class="tok-op">*</span> BN;
... [abridged<span class="tok-op">:</span> truncated at <span class="tok-num">24</span> lines of excerpt] ...</code></pre>
<p>**Family fields:** Convolution: implicit-GEMM + direct; im2col/col2im; depthwise/transposed/3D; CUDA+SYCL+Vulkan+OpenCL+WebGPU.

**Annotations:**

- Implicit-GEMM conv2d (FP16) + FP32 kernel + split-K reduce.- im2col/col2im present; depthwise/transposed/3D variants.- Not checked: other backends' bodies.
<a id="conv-2-convolution-on-vendor-backends-delegation-no-snippet-found-for-source"></a>
## CONV-2. Convolution on vendor backends (delegation; no-snippet-found for source) [#](#conv-2-convolution-on-vendor-backends-delegation-no-snippet-found-for-source)
**Provenance:** PyTorch CUDA conv (cuDNN vendor; `aten/src/ATen/native/cuda/` dispatch only); PyTorch ROCm conv (MIOpen/CK); OpenVINO conv (oneDNN/JIT); Ascend conv (ACLNN vendor); TFLite CL conv (kernels.md records `conv2d.cl` etc.); MPS Convolution.mm (vendor).

Per README, convolution on vendor backends delegates to vendor libraries (cuDNN/MIOpen/oneDNN/ACLNN). No handwritten conv kernel source is present in the clones for those backends (`no-snippet-found` for source); the dispatch/delegation layers are source-present but not kernel code. Recorded for honest coverage status; kernels.md carries the inventory.

*No code block — see notes.*

**Family fields:** Convolution: vendor delegation; coverage status.

**Annotations:**

- Vendor delegation: cuDNN/MIOpen/oneDNN/ACLNN.- no-snippet-found for handwritten conv source on vendor backends.
