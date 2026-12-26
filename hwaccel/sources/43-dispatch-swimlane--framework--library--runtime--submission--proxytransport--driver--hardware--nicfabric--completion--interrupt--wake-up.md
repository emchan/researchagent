# Dispatch swimlane — framework → library → runtime → submission → proxy/transport → driver → hardware → NIC/fabric → completion → interrupt → wake-up [#](#dispatch-swimlane--framework--library--runtime--submission--proxytransport--driver--hardware--nicfabric--completion--interrupt--wake-up)
One row per layer; arrows follow one operator dispatch. Toggle the operation and the
backend: node colour is the evidence status, hover for the source citation, click to jump to the traced
section in the [Dispatch path](#dispatch) tab. Stages marked <i>not checked</i> were not traced
in this environment and are left open rather than filled in.

<div class="dsw-ctl" id="dsw-op"><span class="lbl">Operation</span></div>
<div class="dsw-ctl" id="dsw-be"><span class="lbl">Backend</span></div>
<div class="dsw-scroll" id="dsw-box"></div>
<div class="dsw-legend" id="dsw-legend"></div>
<span class="figcap"><b>Figure 0.1:</b> Dispatch swimlane — framework → library → runtime → driver → hardware → completion → interrupt → wake-up (cross-machine collectives: Dispatch path tab §9)</span>
</div>
<div class="dsw-tip" id="dsw-tip"></div>

<h1 id="end-to-end-accelerator-dispatch-path--framework-op-to-driver-to-hardware-and-back">End-to-end accelerator dispatch path — framework op to driver to hardware and back <a class=perma href="#end-to-end-accelerator-dispatch-path--framework-op-to-driver-to-hardware-and-back" title="Link to this section" aria-label="Permalink to this section">#</a></h1>
Task: hwaccel README step 16. One operator dispatch traced from framework code through the math library, the runtime API, the driver ioctl and command submission, the host MMIO doorbell, device scheduling and execution, the completion write and interrupt, the driver ISR / bottom half, and fence/event synchronization, back up to the framework. Section 9 extends the trace to multi-node collectives (NCCL/RCCL), where the path additionally crosses the host-CPU, GPU→NIC, NIC→switch, and remote-NIC→GPU boundaries between machines. Reference paths: **CUDA** (NVIDIA proprietary user-mode driver + `NVIDIA/open-gpu-kernel-modules`) and **ROCm** (`amdgpu` + `amdkfd` + ROCR/HIP). Level Zero (`intel/compute-runtime`) is added where a source-backed chain exists. Stages with no source in this environment are marked `binary only`, `vendor-doc-only`, `inferred`, or `not checked` — never invented.

**Method.** Every claim below cites project, file, symbol, revision, and line range from a shallow clone pinned on 2026-12-10 (access date for all rows). Clones live in `hwaccel/git-repos/` (environment-specific, gitignored). Revisions: `open-gpu-kernel-modules` f691356, `ROCR-Runtime` ba56a24, `ROCm/clr` (hipamd) 1eb9a9b, `ROCclr` 52639fe, `rocBLAS` defce20, `hipBLASLt` 3a609b0, `composable_kernel` f20c80c, `MIOpen` 0697717, `compute-runtime` 820495d, `linux` 15e8f96 (sparse: `drivers/gpu/drm/amd/*`, `drivers/accel/*`, `drivers/dma-buf`, `include/*`), `pytorch` d2bf5f9 (sparse), `jax` bec0283 (sparse), `openxla/xla` fbc4b68 (sparse), `vllm` 31ee956 (sparse). Licenses: PyTorch BSD-style, JAX/XLA/vLLM Apache-2.0, Linux GPL-2.0, ROCm components MIT/NCSA, `open-gpu-kernel-modules` MIT (per-file headers vary).
