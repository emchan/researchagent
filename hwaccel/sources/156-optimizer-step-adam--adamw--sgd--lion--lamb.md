# Optimizer step (Adam / AdamW / SGD / Lion / LAMB) [#](#optimizer-step-adam--adamw--sgd--lion--lamb)
Canonical rows: [`kernels.md` § Optimizer step](docs/kernels.html). Adam/AdamW/SGD fused + unfused, CPU + accelerator. Per README: verify source, don't infer fusion from names. Source-present: llama.cpp `opt-step-adamw.cu`/`opt-step-sgd.cu` (CUDA) + `opt-step.cpp` (SYCL) + Vulkan `opt_step_adamw.comp`/`opt_step_sgd.comp`; DeepSpeed `multi_tensor_adam.cu` (CUDA) + `cpu_adam.cpp`/`cpu_adam_impl.cpp` (CPU) + `fused_adam.cpp` (CPU op-builder); PyTorch fused Adam is in Apex/TE (not in clone; `no-snippet-found` here).

<a id="opt-1-llamacpp-cuda-adamw-optimizer-step-opt-step-adamwcu"></a>
## OPT-1. llama.cpp CUDA AdamW optimizer step (`opt-step-adamw.cu`) [#](#opt-1-llamacpp-cuda-adamw-optimizer-step-opt-step-adamwcu)
**Provenance:** llama-cpp @ `713fee7f` · `ggml/src/ggml-cuda/opt-step-adamw.cu` L6–L78 (`opt_step_adamw_f32`, full file) + `opt-step-sgd.cu` L1–L49 (full) + `ggml/src/ggml-sycl/opt-step.cpp` L1–L131 + Vulkan `opt_step_adamw.comp` L16–L60 / `opt_step_sgd.comp` · license MIT · languages CUDA/SYCL/SPIR-V · backends CUDA/SYCL/Vulkan · status verified-source.

The fused AdamW step: one kernel per parameter tensor updates weights in place (m/v state buffers, bias correction, weight decay, epsilon). The full 78-line file is shown. The SGD twin (`opt-step-sgd.cu`, 49 lines) and the SYCL/Vulkan equivalents implement the same update. Per README, fusion is verified by the kernel body (single kernel doing the full AdamW update), not by name.

<pre><code><span class="tok-kw">static</span> <span class="tok-kw">__global__</span> <span class="tok-type">void</span> <span class="tok-fn">opt_step_adamw_f32</span>(
    <span class="tok-type">float</span> <span class="tok-op">*</span> <span class="tok-kw">__restrict__</span> x, <span class="tok-kw">const</span> <span class="tok-type">float</span> <span class="tok-op">*</span> <span class="tok-kw">__restrict__</span> g, <span class="tok-type">float</span> <span class="tok-op">*</span> <span class="tok-kw">__restrict__</span> g_m, <span class="tok-type">float</span> <span class="tok-op">*</span> <span class="tok-kw">__restrict__</span> g_v,
    <span class="tok-kw">const</span> <span class="tok-type">float</span> <span class="tok-op">*</span> <span class="tok-kw">__restrict__</span> pars, <span class="tok-kw">const</span> <span class="tok-type">int64_t</span> k) {

    <span class="tok-kw">const</span> <span class="tok-type">int64_t</span> i <span class="tok-op">=</span> (<span class="tok-type">int64_t</span>) <span class="tok-kw">blockIdx</span>.x<span class="tok-op">*</span><span class="tok-kw">blockDim</span>.x <span class="tok-op">+</span> <span class="tok-kw">threadIdx</span>.x;

    <span class="tok-kw">if</span> (i <span class="tok-op">>=</span> k) {
        <span class="tok-kw">return</span>;
    }

    <span class="tok-kw">const</span> <span class="tok-type">float</span> alpha  <span class="tok-op">=</span> pars[<span class="tok-num">0</span>];
    <span class="tok-kw">const</span> <span class="tok-type">float</span> beta1  <span class="tok-op">=</span> pars[<span class="tok-num">1</span>];
    <span class="tok-kw">const</span> <span class="tok-type">float</span> beta2  <span class="tok-op">=</span> pars[<span class="tok-num">2</span>];
    <span class="tok-kw">const</span> <span class="tok-type">float</span> eps    <span class="tok-op">=</span> pars[<span class="tok-num">3</span>];
    <span class="tok-kw">const</span> <span class="tok-type">float</span> wd     <span class="tok-op">=</span> pars[<span class="tok-num">4</span>];
    <span class="tok-kw">const</span> <span class="tok-type">float</span> beta1h <span class="tok-op">=</span> pars[<span class="tok-num">5</span>];
    <span class="tok-kw">const</span> <span class="tok-type">float</span> beta2h <span class="tok-op">=</span> pars[<span class="tok-num">6</span>];

    <span class="tok-kw">const</span> <span class="tok-type">float</span> gi <span class="tok-op">=</span> g[i];
    <span class="tok-kw">const</span> <span class="tok-type">float</span> gmi <span class="tok-op">=</span> g_m[i]<span class="tok-op">*</span>beta1 <span class="tok-op">+</span>    gi<span class="tok-op">*</span>(<span class="tok-num">1.0f</span> <span class="tok-op">-</span> beta1);
    <span class="tok-kw">const</span> <span class="tok-type">float</span> gvi <span class="tok-op">=</span> g_v[i]<span class="tok-op">*</span>beta2 <span class="tok-op">+</span> gi<span class="tok-op">*</span>gi<span class="tok-op">*</span>(<span class="tok-num">1.0f</span> <span class="tok-op">-</span> beta2);

    g_m[i] <span class="tok-op">=</span> gmi;
    g_v[i] <span class="tok-op">=</span> gvi;
... [abridged<span class="tok-op">:</span> truncated at <span class="tok-num">24</span> lines of excerpt] ...</code></pre>
<p>**Family fields:** Optimizer: fused AdamW/SGD; in-place; state buffers; CUDA/SYCL/Vulkan.

**Annotations:**

- Single fused kernel: full AdamW update (m/v/bias-correction/decay/eps).- SGD twin + SYCL/Vulkan equivalents.- Fusion verified by body, not name.
<a id="opt-2-deepspeed-multi-tensor-adam-multi_tensor_adamcu--cpu-adam-cpu_adamcpp"></a>
## OPT-2. DeepSpeed multi-tensor Adam (`multi_tensor_adam.cu`) + CPU Adam (`cpu_adam.cpp`) [#](#opt-2-deepspeed-multi-tensor-adam-multi_tensor_adamcu--cpu-adam-cpu_adamcpp)
**Provenance:** deepspeed @ `c5423193` · `csrc/adam/multi_tensor_adam.cu` L33–L129 (`AdamFunctor`, abridged) + L129 (`multi_tensor_adam_cuda`) + `csrc/adam/cpu_adam.cpp` L1–L60 (pybind bindings) + `cpu_adam_impl.cpp` + `csrc/cpu/adam/fused_adam.cpp` + `op_builder/cpu/cpu_adam.py`/`cpu_lion.py`/`fused_adam.py` · license Apache-2.0 · language CUDA C++ / C++ · backends CUDA + CPU · status verified-source, abridged.

DeepSpeed's multi-tensor Adam: the `AdamFunctor` (L34) is a functor applied per-chunk over a list of parameter tensors (one launch per chunk, many tensors — the "multi-tensor" pattern). The CPU path (`cpu_adam.cpp` pybind bindings → `cpu_adam_impl.cpp`) exposes `adam_update`/`adam_update_scaled`/`adam_rollback` and a ZenFlow overlapped variant. The op-builder Python files (`cpu_adam.py`, `cpu_lion.py`, `fused_adam.py`) select implementations at build time. Per README, `FusedAdam`/`FusedLion`/`FusedLamb` names are verified against source where present (the CPU Adam is source-present; the CUDA `FusedLion`/`FusedLamb` are op-builder selections, `not-checked` for kernel bodies).

<pre><code><span class="tok-kw">template</span> <span class="tok-op"><</span><span class="tok-kw">typename</span> T, <span class="tok-kw">typename</span> index_t<span class="tok-op">></span>
<span class="tok-kw">struct</span> AdamFunctor {
    <span class="tok-kw">__device__</span> <span class="tok-kw">__forceinline__</span> <span class="tok-type">void</span> <span class="tok-kw">operator</span>()(<span class="tok-type">int</span> chunk_size,
                                               <span class="tok-kw">volatile</span> <span class="tok-type">int</span><span class="tok-op">*</span> noop_gmem,
                                               TensorListMetadata<span class="tok-op"><</span><span class="tok-num">4</span><span class="tok-op">>&</span> tl,
                                               <span class="tok-kw">const</span> <span class="tok-type">float</span> beta1,
                                               <span class="tok-kw">const</span> <span class="tok-type">float</span> beta2,
                                               <span class="tok-kw">const</span> <span class="tok-type">float</span> beta1_correction,
                                               <span class="tok-kw">const</span> <span class="tok-type">float</span> beta2_correction,
                                               <span class="tok-kw">const</span> <span class="tok-type">float</span> epsilon,
                                               <span class="tok-kw">const</span> <span class="tok-type">float</span> lr,
                                               adamMode_t mode,
                                               <span class="tok-kw">const</span> <span class="tok-type">float</span> decay)
    {
        <span class="tok-com">// I'd like this kernel to propagate infs/nans.</span>
        <span class="tok-com">// if(*noop_gmem == 1)</span>
        <span class="tok-com">//   return;</span>

        index_t tensor_loc <span class="tok-op">=</span> tl.block_to_tensor[<span class="tok-kw">blockIdx</span>.x];

        <span class="tok-com">// potentially use to pass in list of scalar</span>
        <span class="tok-com">// int tensor_num = tl.start_tensor_this_launch + tensor_loc;</span>

        index_t chunk_idx <span class="tok-op">=</span> tl.block_to_chunk[<span class="tok-kw">blockIdx</span>.x];
... [abridged<span class="tok-op">:</span> truncated at <span class="tok-num">24</span> lines of excerpt] ...</code></pre>
<p>**Family fields:** Optimizer: multi-tensor Adam (CUDA+CPU); AdamW/SGD/Lion/LAMB via op-builder; fused verified by source.

**Annotations:**

- Multi-tensor pattern: one functor over many tensors per chunk.- CPU Adam: pybind bindings + impl + ZenFlow overlapped variant.- Op-builder selects fused variants at build time.- Not checked: FusedLion/FusedLamb CUDA kernel bodies.
<a id="opt-3-optimizer-on-other-backends-no-snippet-found--vendor"></a>
## OPT-3. Optimizer on other backends (no-snippet-found / vendor) [#](#opt-3-optimizer-on-other-backends-no-snippet-found--vendor)
**Provenance:** PyTorch fused Adam (Apex/TransformerEngine — not in clone; `no-snippet-found`); Ascend NPU fused LAMB/Lion (findings.md `2b14a066b`, vendor ACLNN); Gaudi fused Adam (kernels.md, vendor); MPS FusedAdamKernel.mm (kernels.md, vendor MPS); XLA optimizer fusion (compiler fusion, findings.md).

Per README, optimizer fusion is verified against source where present. The clones carry source-present optimizer kernels for CUDA (llama.cpp, DeepSpeed) and CPU (DeepSpeed); NPU/HPU/MPS optimizer fusion is vendor-side (`no-snippet-found` for kernel source in these clones). Recorded for honest coverage status.

*No code block — see notes.*

**Family fields:** Optimizer: coverage status by backend.

**Annotations:**

- Source-present: CUDA + CPU (llama.cpp, DeepSpeed).- Vendor/no-source: NPU/HPU/MPS/PyTorch-fused (not in clone).
