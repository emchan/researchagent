# What the call graph shows [#](#what-the-call-graph-shows)
- **vLLM** centralises capability detection in `Platform` subclasses
(`vllm/platforms/cuda.py`, `cpu.py`, `rocm.py`, `xpu.py`, `tpu.py`): `get_device_capability`, `get_device_name`, `is_pin_memory_available` and `is_fully_connected` are called from model runners, KV-cache managers and distributed setup, which is exactly where backend-specific code is selected.

- **sglang** calls `amx_utils.py` helpers from model/quantization layers to
choose AMX kernels for Intel CPUs; **PyTorch** routes capability checks through `torch.cuda` / `torch.xpu` device guards into ATen's per-device kernels.

- **llama.cpp** implements capability as a backend *interface*: each `ggml-*`
backend supplies `supports_op` / `supports_buft` / `init` callbacks, and the registry (`ggml-backend-reg.cpp`, `ggml-backend-meta.cpp`) calls them to select a device for each tensor op — the clearest non-CUDA dispatch structure in the set.

- **SYCL runtime / DirectML** expose capability through UR Level Zero device-info
queries and D3D12 device/feature interfaces respectively; see [`docs/kernels.html`](docs/kernels.html) for the corresponding kernels and [`docs/findings.html`](docs/findings.html) for the commit evidence.

Regenerate: `python3 helpers/make_callgraph.py`. Related: [`findings.md`](docs/findings.html), [`kernels.md`](docs/kernels.html), [`dependencies.md`](docs/dependencies.html), [`index.html`](index.html) (interactive).
<div class="takeaways"><strong>Takeaways — Call graph</strong>- Call graphs show how frameworks reach kernels through libraries and runtimes.- Hot paths cluster around a few dispatch hubs; optimize those first.- Missing edges usually mark abstraction boundaries worth inspecting.</div></div></section>
<section class="panel" id="network-isolation"><div class="doc"><h1 id="network-isolation-at-the-container-level-nvidia-cpus-gracevera--bluefield-dpus">Network isolation at the container level: NVIDIA CPUs (Grace/Vera) + BlueField DPUs <a class=perma href="#network-isolation-at-the-container-level-nvidia-cpus-gracevera--bluefield-dpus" title="Link to this section" aria-label="Permalink to this section">#</a></h1>
Research note, 2026-12-22. Question: how do NVIDIA CPUs work with DPUs for network isolation at the container level? Short answer: the host CPU (Grace/Vera class Arm) is deliberately kept **off** the network data path; the DPU's embedded Arm subsystem owns the NIC's embedded switch (eswitch) and enforces the isolation boundary, so containers are isolated by hardware/policy on the DPU rather than by host-kernel software the host CPU controls.
