# 10. TPU / NPU / HPU / Neuron / MUSA kernels [#](#10-tpu--npu--hpu--neuron--musa-kernels)
- **JAX/XLA TPU** — `jax/experimental/pallas/ops/tpu/`: `flash_attention.py`, `matmul.py`,
`all_gather.py`, `paged_attention/`, `ragged_paged_attention/`, `splash_attention/`, `megablox/`, `random/`, `example_kernel.py`; SparseCore support in `jax/experimental/pallas/tpu_sc.py` + `jax/_src/pallas/mosaic/` (and the closed `libtpu` runtime).

- **vLLM TPU** — `vllm/vllm/platforms/tpu.py` delegating to `tpu_inference` + `nixl`
(`vllm e7596371a4`, `ba1fcd84a7`, `484e22bc18`, `af6e19f50f`).

- **Ascend NPU** — `llama-cpp/ggml/src/ggml-cann/` (`aclnn_ops.cpp`, `acl_tensor.cpp`,
`ggml-cann.cpp` — ACLNN graph calls instead of hand kernels); DeepSpeed fused NPU ops (`deepspeed 2b14a066b`, `f7a717775`, graph ops `478228b64`, pinned CANN memory `0ca14e831`); SGLang NPU backends (`sglang 51b06ff44f`, `043438926d`); `torch_npu` used by Transformers.

- **Habana Gaudi (HPU)** — `deepspeed/op_builder/hpu/` (+ `op_builder/{cpu,xpu,npu,klxpu,mlu,supa}/`),
`deepspeed/csrc/`; TGI Gaudi backend (`tgi/server/` HPU path, `24c2bff6` GIDX GPTQ, `ebb26f0c` MLA+EP, `83947767` perf).

- **AWS Neuron** — Transformers Neuron static-shape compile (`transformers 26754696fd`);
Diffusers Neuron TP + TorchNeuron (`7d2e86a85`, `40e551a43`, `411398432`); TGI `optimum-neuron` bumps (`8801ba12`, `238fbd4d`, `79183d16`).

- **Moore Threads MUSA** — `llama-cpp/ggml/src/ggml-musa/` (`mudnn.cu`/`mudnn.cuh`:
cuDNN→muDNN shim built by the MUSA toolchain); SGLang MUSA FA3 + portable breakable-graph capture status + iGPU host-memory accounting (`724e23c951`, `a863ea5e20`, `0580e941ef`, `cd8ed1bb55`, `d08d15985b`).

- **Intel NPU / OpenVINO** — `llama-cpp/ggml/src/ggml-openvino/` (`ggml-openvino.cpp`,
`ggml-quants.cpp`, `ggml-decoder.cpp`, `model-cache.cpp`, `device/`): graph-level inference on CPU/GPU/NPU through OpenVINO instead of hand kernels; Transformers OpenVINO exporter fusing attention/RoPE/KV cache (`transformers 72b487d158`).

<hr>
