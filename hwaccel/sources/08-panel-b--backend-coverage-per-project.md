# Panel B — backend coverage per project [#](#panel-b--backend-coverage-per-project)
A heat table of the 686 rows in `findings.db` (`select project, backend, count(*)`): blue = CUDA (the CUDA-feature / CUDA-bug category), green = non-CUDA backends, amber = portable codegen (Triton) and CPU/SIMD. Totals per project: pytorch 52, llama-cpp 51, vllm 39, sglang 34, tgi 34, tensorflow 30, deepspeed 26, sycl-compiler 26, transformers 26, jax 22, triton 22, diffusers 21, directml 20, rccl 19, thunderkittens 19, cutlass 18, deep-ep 18, flash-attention 18, nccl 18, sycl-tla 18, xformers 18, deep-gemm 16, sageattention 15, msccl 12, cuda-tile 9, megakernels 4.

Totals per backend: cuda 195, rocm 112, sycl 35, xpu 34, amx 33, opencl 25, vulkan 25, cpu 23, ipex 21, dml 20, metal 18, triton 16, npu 10, tpu 10, neuron 7, hpu 5, musa 5, oneapi 5, webgpu 3, mlu 1, onnx 1, openvino 1.

<pre><code>
<span class="tok-com">-- reproduce Panel B</span>
<span class="tok-kw">select</span> project<span class="tok-op">,</span> backend<span class="tok-op">,</span> <span class="tok-fn">count</span><span class="tok-op">(*)</span> <span class="tok-kw">from</span> findings <span class="tok-kw">group</span> <span class="tok-kw">by</span> project<span class="tok-op">,</span> backend <span class="tok-kw">order</span> <span class="tok-kw">by</span> project<span class="tok-op">,</span> <span class="tok-fn">count</span><span class="tok-op">(*)</span> <span class="tok-kw">desc</span><span class="tok-op">;</span>
</code></pre>
