# 8. Triton kernels [#](#8-triton-kernels)
- **Triton** — `python/triton_kernels/triton_kernels/`: `matmul.py`, `reduce.py`, `topk.py`,
`swiglu.py`, `compaction.py`, `numerics.py`, `distributed.py`, `tensor.py`, `specialize.py`, `target_info.py`, `roofline.py`, `fpsan.py`, `proton_opts.py`, `meta.py` + per-target `*_details/` dirs; backends `third_party/nvidia/`, `third_party/amd/`, `third_party/proton/`.

- **xFormers** — `xformers/ops/_triton/`: `rmsnorm_kernels.py`, `rope_padded_kernels.py`,
`tiled_matmul_kernels.py`, `k_index_select_cat.py`, `k_scaled_index_add.py`; the `triton_splitk` memory-efficient attention kernel is the AMD/portable path (`xformers 08d670ad`, `89d3014f`, `14f0a4fc`, `13be5b51`).

- **vLLM** — `vllm/kernels/triton/` (`activation.py`, `fused_pre_fc_norms.py`,
`fused_sigmoid_gate_mul.py`, `qkv_padded_fp8_quant.py`), `vllm/kernels/{helion,oink_ops.py}`, `vllm/v1/attention/backends/` Triton backends, `requirements/{cpu,xpu}.txt` pin `triton-cpu` and `triton==3.9.0+xpu`.

- **SGLang** — `python/sglang/srt/layers/attention/triton_backend.py`,
`triton_backend_hip.py`, `triton_draft_hip.py`, `aiter_triton_mla.py`, `python/sglang/srt/layers/quantization/triton_*`, `sgl-kernel` Triton fallbacks.

- **JAX** — `jax/_src/pallas/triton/` and `jax/experimental/pallas/ops/gpu/` (Pallas→Triton
lowering), `jax/experimental/pallas/triton.py`.

- **PyTorch Inductor** — Triton templates in `torch/_inductor/codegen/triton.py` and
`torch/_inductor/kernel/` (mm, attention, softmax, reduction templates) + `torch/_inductor/template_heuristics/`.

- **TensorFlow/XLA** — `tensorflow/third_party/xla/xla/backends/gpu/codegen/triton/` and
`autotuner/triton/`, with `third_party/triton/intel_xpu/` for XPU (findings `211fc6c652e`, `a48285a5614`, `ff4121e6acc`, `b35aeaca374`, `34eafdbbca2`).

<hr>
