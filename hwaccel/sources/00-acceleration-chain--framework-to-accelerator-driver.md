# Acceleration chain — framework to accelerator driver [#](#acceleration-chain--framework-to-accelerator-driver)
AI software stacks reach accelerator hardware through libraries, then the Linux
compute framework, then the device driver and finally the AI accelerator. Hover a stage for details.

<div class="doc">
<div class="chain-flow">
<div class="chain-node" data-chain="AI Framework" title="AI Framework — PyTorch / TensorFlow / JAX / vLLM / SGLang / TGI: application-level model execution; dispatches kernels and collectives through libraries."><div class="chain-name">AI Framework</div><div class="chain-tag"><a href="docs/software/pytorch.html">PyTorch</a> / <a href="docs/software/tensorflow.html">TensorFlow</a> / <a href="docs/software/jax.html">JAX</a> / <a href="docs/software/vllm.html">vLLM</a> / <a href="docs/software/sglang.html">SGLang</a> / <a href="docs/software/tgi.html">TGI</a> / …</div><div class="chain-det">Application-level model execution; dispatches kernels and collectives through libraries.</div></div>
<div class="chain-link"></div>
<div class="chain-node" data-chain="AI Library" title="AI Library — NCCL / RCCL / oneCCL / DeepEP / DeepGEMM / ROCm / oneDNN / XLA / Triton / MSCCL: collective kernels, GEMM/MoE, attention, memory management (DMA-BUF / SHMEM / USM)."><div class="chain-name">AI Library</div><div class="chain-tag"><a href="docs/software/nccl.html">NCCL</a> / <a href="docs/software/rccl.html">RCCL</a> / oneCCL / <a href="docs/software/deep-ep.html">DeepEP</a> / <a href="docs/software/deep-gemm.html">DeepGEMM</a> / ROCm / oneDNN / <a href="docs/software/triton.html">Triton</a> / <a href="docs/software/msccl.html">MSCCL</a></div><div class="chain-det">Collective kernels, GEMM/MoE, attention and memory management (DMA-BUF / SHMEM / USM).</div></div>
<div class="chain-link"></div>
<div class="chain-node" data-chain="Linux Compute Driver" title="Linux Compute Driver — DRM_ACCEL / DRM / DMA-BUF / GEM / scheduler: Compute Acceleration Framework and DRM compute path owning scheduling, allocation and fault isolation for ML accelerators."><div class="chain-name">Linux Compute Driver</div><div class="chain-tag"><a href="docs/drivers.html">DRM_ACCEL</a> / DRM / DMA-BUF / GEM / scheduler</div><div class="chain-det">Compute Acceleration Framework and DRM compute path owning scheduling, allocation and faults for ML accelerators.</div></div>
<div class="chain-node" data-chain="AI Accelerator Hardware" title="AI Accelerator Hardware — AMD AI Engine / Intel NPU / Arm Ethos-U / Qualcomm Cloud AI / Rocket / Habana AI: NPU or GPU silicon executing inference/training workloads."><div class="chain-name">AI Accelerator Hardware</div><div class="chain-tag">AMD AI Engine / Intel NPU / Arm Ethos-U / Qualcomm Cloud AI / Rocket / Habana AI</div><div class="chain-det">NPU or GPU silicon that executes inference/training workloads; see the backend catalog in <a href="docs/kernels.html">docs/kernels.html</a>.</div></div>
</div>
<div class="chain-legend">Layers correspond to the framework &rarr; library &rarr; driver &rarr; hardware mapping catalogued in <a href="docs/drivers.html"><code>docs/drivers.html</code></a>.</div>
<span class="figcap"><b>Figure 2.1.1:</b> Framework → library → driver → hardware chain infographic (executive summary)</span>
</div>
</div>
