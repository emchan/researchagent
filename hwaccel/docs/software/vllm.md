# Findings — vllm

Generated from [`findings.db`](../../findings.db) — 39 findings across 6 backends. See also [`findings.md`](../findings.md) (all projects) and [`findings.html`](../findings.html) (interactive).

## Summary table

| Backend | Findings | Latest commit (date) | Example |
|---|---:|---|---|
| `rocm` | 9 | `63fa68bc70a2` (2026-11-30) | [ROCm][Bugfix] Fix RDNA4 Octave build with a GCC host compiler (#70859) |
| `cuda` | 8 | `b11d81e1eb9d` (2026-12-01) | [Fast Start] Support DP-shared pinned Qwen4Exp PLE tables in preload daemon (#70786) |
| `xpu` | 6 | `765e83ab406f` (2026-11-30) | [XPU][KV Offload] Allow async_init on XPU (#70522) |
| `amx` | 6 | `42472f99036e` (2026-10-19) | [CPU][Bugfix] Flatten >2-D activations in the AMX int8 W8A8 linear path (#61965) |
| `ipex` | 6 | `cb9574eb8528` (2026-02-11) | [XPU][9/N] clean up existing ipex code/doc (#34111) |
| `tpu` | 4 | `484e22bc1880` (2026-01-16) | [TPU][Core] Enable Pipeline Parallelism on TPU backend (#28506) |
| **all** | **39** | | |

## Findings

### 1. [ROCm][Perf][DSv4.1] Support dynamic EPLB with AITER MegaMoE (#70258)

- **Commit:** `728ed0bb3b4bd1d9325d05284e4b21db4231f58c`
- **Author / Date:** Shanshan Shen (2026-11-29)
- **File:** `tests/models/test_deepseek_v4_aiter_mega_moe.py`
- **Backend:** `rocm`
- **Notes:** ROCm: supports dynamic EPLB (expert-parallel load balancing) with the AITER MegaMoE kernel for DeepSeek V4.1 on AMD, rebalancing experts per-forward.

### 2. [ROCm] Enable Octave KV on RDNA4 with native HIP kernels (#67844)

- **Commit:** `dbec96b35c83b97e240b2b3e6932e58b47e569f6`
- **Author / Date:** big_yellow_duck (2026-11-29)
- **File:** `csrc/attention/octave_rdna4/kernels.h`
- **Backend:** `rocm`
- **Notes:** ROCm: enables Octave KV cache on RDNA4 using native HIP kernels, bringing the AMD attention/KV path to consumer/workstation Radeon silicon.

### 3. [ROCm][Perf] Extend ROCM_SEGMENTED_ATTN to D=512 for Gemma 4 (#62666)

- **Commit:** `88c83af2eee82185a12286737396ad58c296968e`
- **Author / Date:** big_yellow_duck (2026-11-28)
- **File:** `tests/kernels/attention/test_segmented_attention.py`
- **Backend:** `rocm`
- **Notes:** ROCm: extends the ROCM_SEGMENTED_ATTN kernel to head-dim 512 for Gemma 4, widening the AMD-native attention kernel's shape coverage.

### 4. [Bugfix][ROCm] Kimi-K3: don't bake the fused decode MLA path into PIECEWISE graphs (#66578)

- **Commit:** `e2c96445a5814fa44f1ba79cb299b3656c634481`
- **Author / Date:** Samu Tamminen (2026-11-19)
- **File:** `tests/models/kimi_k3/test_amd_mla_direct_return.py`
- **Backend:** `rocm`
- **Notes:** ROCm bugfix: Kimi-K3 no longer bakes the fused decode MLA path into PIECEWISE CUDA/HIP graphs, fixing wrong/failed graph replay on AMD.

### 5. [ROCm] Fuse output proj to MoE topk and sort for M3.1 decode (#67072)

- **Commit:** `9929e84fd5b4a480263ed852e3c87e6d9d06c432`
- **Author / Date:** Vinayak Gokhale (2026-11-16)
- **File:** `vllm/models/deepseek_v41/amd/mono/common/ops.py`
- **Backend:** `rocm`
- **Notes:** ROCm: fuses the output projection into MoE topk+sort for MiniMax M3.1 decode, reducing kernel launches on AMD.

### 6. [ROCm] Update ROCm to 10.1 and MORI to v1.2.4 and amd-smi fixes (#62536)

- **Commit:** `649a7d505d5417180507bea007bc969e231d2c09`
- **Author / Date:** rasmith (2026-11-27)
- **File:** `tools/vllm-rocm/therock_wheels.py`
- **Backend:** `rocm`
- **Notes:** ROCm: bumps the ROCm base to 10.1, MORI to v1.2.4, and fixes amd-smi usage — toolchain/transport upgrade for the AMD platform.

### 7. [ROCm] Skip RTLD_GLOBAL libtorch_cpu.so promotion when HSA_TOOLS_LIB is set (#64752)

- **Commit:** `e5515106efc2cbdd51c84a5428062c6b5db90566`
- **Author / Date:** Gurpreet Singh Dhami (2026-11-27)
- **File:** `tests/utils_/test_rocm_rtld_global_skip.py`
- **Backend:** `rocm`
- **Notes:** ROCm bugfix: skips the RTLD_GLOBAL promotion of libtorch_cpu.so when HSA_TOOLS_LIB is set, avoiding symbol clashes that break ROCr profiling tools.

### 8. [ROCm][Bugfix] Fix RDNA4 Octave build with a GCC host compiler (#70859)

- **Commit:** `63fa68bc70a245cadf07c8e72f6233ce589faea2`
- **Author / Date:** Micah Williamson (2026-11-30)
- **File:** `csrc/attention/octave_rdna4/kernels.h`
- **Backend:** `rocm`
- **Notes:** ROCm bugfix: fixes the RDNA4 Octave build when using a GCC host compiler (previously only clang/HIPCC worked).

### 9. [Feature][ROCm] Add MoRI-IO data transport for the EC CPU connector (#63674)

- **Commit:** `356cac99cec394690a4004c0d61bca81aedbd37d`
- **Author / Date:** nitsingh2 (2026-11-30)
- **File:** `vllm/distributed/ec_transfer/ec_connector/cpu/data/moriio.py`
- **Backend:** `rocm`
- **Notes:** ROCm: adds the MoRI-IO data transport for the EC CPU connector, an AMD GPU-initiated (WRITE-mode) transfer path for prefix cache on non-NVIDIA.

### 10. [Kernel][XPU] Tensor-descriptor Q loads in Triton MLA decode attention (#64881)

- **Commit:** `69d3af837daa895239a930562629251271636a3f`
- **Author / Date:** Artur Fierka (2026-11-25)
- **File:** `tests/kernels/attention/test_triton_decode_attention.py`
- **Backend:** `xpu`
- **Notes:** XPU: uses tensor-descriptor Q loads in the Triton MLA decode attention kernel, improving Intel-GPU memory access patterns for multi-head latent attention.

### 11. [XPU][LoRA] Support MXFP4 MoE LoRA via XpuFusedMoe hooks (#62631)

- **Commit:** `3b0c94e6355458142d481d4a68a56461b00bf1ce`
- **Author / Date:** Chaojun Zhang (2026-11-25)
- **File:** `vllm/model_executor/layers/fused_moe/experts/xpu_moe.py`
- **Backend:** `xpu`
- **Notes:** XPU: supports MXFP4 MoE LoRA through XpuFusedMoe hooks, bringing block-scaled FP4 MoE+LoRA to Intel GPUs.

### 12. [XPU] Flatten N-D input in XPU W8A16 FP8 linear kernel (#68308)

- **Commit:** `6d6875ed930241d78d86d576aee85a0d9069468d`
- **Author / Date:** zofia (2026-11-25)
- **File:** `vllm/_xpu_ops.py`
- **Backend:** `xpu`
- **Notes:** XPU: flattens N-D input in the XPU W8A16 FP8 linear kernel, fixing shape handling for the Intel FP8 linear path.

### 13. [XPU] Enable XPU graph mode for 6 recipes (#69605)

- **Commit:** `d51a5147112a31dfbed08cfa4b774c27c34ce90d`
- **Author / Date:** liuzhenwei (2026-11-25)
- **File:** `recipes/models/Qwen/Qwen3.5-4B.yaml`
- **Backend:** `xpu`
- **Notes:** XPU: enables XPU graph mode (HIP/SYCL-graph analog of CUDA graphs) for six model recipes, validating graph capture on Intel GPUs.

### 14. [XPU][LoRA] Use dense GEMM for single-adapter prefill batches (#66752)

- **Commit:** `ace48d894c74fd2580897abdba90359d7429ae0e`
- **Author / Date:** Guancheng Fu (2026-11-25)
- **File:** `tests/lora/test_punica_xpu_ops.py`
- **Backend:** `xpu`
- **Notes:** XPU: uses a dense GEMM for single-adapter LoRA prefill batches on Intel GPUs, avoiding the grouped path when it is slower.

### 15. [XPU][KV Offload] Allow async_init on XPU (#70522)

- **Commit:** `765e83ab406f47b0565c4f0bb6f4192dda4cb4d0`
- **Author / Date:** Chaojun Zhang (2026-11-30)
- **File:** `vllm/v1/kv_offload/cpu/spec.py`
- **Backend:** `xpu`
- **Notes:** XPU: allows async_init for KV offload on Intel GPUs, overlapping host<->device KV transfers with compute on XPU.

### 16. [Refactor][TPU] Remove torch_xla path and use tpu-inference (#30808)

- **Commit:** `e7596371a403903218ded3a9f446981fde5737f5`
- **Author / Date:** weiyu (2026-01-07)
- **File:** `vllm/platforms/tpu.py`
- **Backend:** `tpu`
- **Notes:** TPU: removes the in-tree torch_xla execution path and switches to the tpu-inference package, re-homing TPU kernels outside vLLM.

### 17. [TPU] add tpu_inference (#27277)

- **Commit:** `ba1fcd84a7f1dc907c17bf4ba4fab6762a9f33a1`
- **Author / Date:** Johnny Yang (2025-11-26)
- **File:** `vllm/platforms/tpu.py`
- **Backend:** `tpu`
- **Notes:** TPU: adds the tpu_inference platform/backend entry point, the initial Google TPU support in vLLM.

### 18. [TPU][Core] Enable Pipeline Parallelism on TPU backend (#28506)

- **Commit:** `484e22bc1880bcf87c51164ba2ae4e25b7a432e9`
- **Author / Date:** Chenyaaang (2026-01-16)
- **File:** `vllm/v1/executor/multiproc_executor.py`
- **Backend:** `tpu`
- **Notes:** TPU: enables pipeline parallelism on the TPU backend.

### 19. [Perf][BatchInvariant] Use breakable CUDA graphs for MXFP4 models (#68467)

- **Commit:** `56a7bf43c4adbd9d893ed7a311620f09f09539ca`
- **Author / Date:** Isaac M. Thompson (2026-11-30)
- **File:** `tests/test_config.py`
- **Backend:** `cuda`
- **Notes:** Perf: uses breakable CUDA graphs for MXFP4 models so graph replay survives ops that cannot be captured (e.g. host-syncing quantization paths).

### 20. [Refactor] Move CUDA graph sizing policy into Platform (#68552)

- **Commit:** `cf2e8d036a5dd28a3bde0d831a9794a0b1e036dd`
- **Author / Date:** Bo Pang (2026-11-18)
- **File:** `vllm/platforms/cuda.py`
- **Backend:** `cuda`
- **Notes:** Refactor: moves the CUDA-graph sizing policy into the Platform abstraction so each backend (CUDA/ROCm/XPU/TPU) can choose its own graph sizes.

### 21. [Deprecation] Deprecate `cudagraph_copy_inputs` and remove the compiler-managed input copy (#69675)

- **Commit:** `955da92c65cf749b176f4866502c18dd5183c151`
- **Author / Date:** Harry Mellor (2026-11-26)
- **File:** `tests/compile/fullgraph/test_simple.py`
- **Backend:** `cuda`
- **Notes:** Deprecation: removes cudagraph_copy_inputs and the compiler-managed input copy, cutting a redundant device copy per graph replay.

### 22. [Perf][Multimodal] Encoder CUDA graphs for the Qwen3-Omni / Qwen3-ASR audio tower (#68831)

- **Commit:** `f8b29fab414884206460fe63b983ca34fc6e3e9b`
- **Author / Date:** Deepanker Kumeria (2026-11-20)
- **File:** `tests/v1/cudagraph/test_encoder_cudagraph.py`
- **Backend:** `cuda`
- **Notes:** Perf: adds encoder CUDA graphs for the Qwen3-Omni / Qwen3-ASR audio tower, capturing the vision/audio encoder as a replayable graph.

### 23. [Bugfix] Fix oversized piecewise CUDA graphs for Gemma3n cross-decoder (#68944)

- **Commit:** `6cbea92cb2f17d49e0a35e52313413a0f45dbd46`
- **Author / Date:** searlion (2026-11-24)
- **File:** `vllm/model_executor/models/gemma3n.py`
- **Backend:** `cuda`
- **Notes:** Bugfix: fixes oversized piecewise CUDA graphs for Gemma3n cross-decoder, preventing capture of more nodes than the graph budget allows.

### 24. [KV Offload] GDS kv offloading support (#66805)

- **Commit:** `5446e33049e9457a1d86808b4fb69b494654e6d0`
- **Author / Date:** Effi Ofer (2026-11-26)
- **File:** `vllm/v1/kv_offload/factory.py`
- **Backend:** `cuda`
- **Notes:** KV offload: adds GDS (GPU Direct Storage) offloading so KV pages move between NVMe and device memory, bypassing the host bounce buffer.

### 25. [Fast Start] Support DP-shared pinned Qwen4Exp PLE tables in preload daemon (#70786)

- **Commit:** `b11d81e1eb9dfbba23b3a0a8a5e4473b5e4e6677`
- **Author / Date:** Isotr0py (2026-12-01)
- **File:** `vllm/models/qwen4_exp/common/ple.py`
- **Backend:** `cuda`
- **Notes:** Fast start: supports data-parallel-shared pinned host tables for Qwen4Exp PLE in the preload daemon, reusing one pinned (cudaHostAlloc) buffer across DP workers.

### 26. [KV Offload] Share replicated MLA KV per host (#69677)

- **Commit:** `d6194665679ba4d8e3062cb1b409e8f1136aa22a`
- **Author / Date:** Itay Etelis (2026-11-25)
- **File:** `tests/v1/kv_connector/unit/offloading_connector/test_config.py`
- **Backend:** `cuda`
- **Notes:** KV offload: shares replicated MLA KV per host, deduplicating host-side (pinned) KV pages for replicated MLA caches.

### 27. [Core][TPU] Support TPU Data Parallalism (#27365)

- **Commit:** `af6e19f50f1d5d0c3801948c3ab17b2af231c259`
- **Author / Date:** wenxindongwork (2025-11-01)
- **File:** `vllm/entrypoints/llm.py`
- **Backend:** `tpu`
- **Notes:** TPU: supports TPU data parallelism in the core engine.

### 28. [CPU] [Feat]  Add native AMX-FP8 attention impl for Diamond Rapids (#49410)

- **Commit:** `1c344ed41e1e3bd44d5836fbcf5ddceb56ef5ab9`
- **Author / Date:** zhao, zhenhui (2026-09-06)
- **File:** `csrc/cpu/cpu_attn_amx_fp8.hpp`
- **Backend:** `amx`
- **Notes:** CPU/AMX: adds a native AMX-FP8 attention implementation for Diamond Rapids, using AMX tile instructions (with FP8) for the attention matmuls on Intel CPUs.

### 29. [CPU] Add AMX-only high-performance MLA backend for DeepSeek V2/V3/R1 (#52616)

- **Commit:** `e4d61d0d222ad21437a1507bb34ca7e916aac880`
- **Author / Date:** Li, Jiang (2026-08-19)
- **File:** `tests/kernels/attention/test_amx_mla.py`
- **Backend:** `amx`
- **Notes:** CPU/AMX: adds an AMX-only high-performance MLA (multi-head latent attention) backend for DeepSeek V2/V3/R1 on Intel Xeon.

### 30. [CPU] Add fused GDN support for AMX CPU platform (#42707)

- **Commit:** `b4601ad43ff7ff2b9e2f52379144481e45bcf6c5`
- **Author / Date:** Li, Jiang (2026-05-18)
- **File:** `csrc/cpu/sgl-kernels/conv.cpp`
- **Backend:** `amx`
- **Notes:** CPU/AMX: adds fused gated-delta-net (GDN) support for the AMX CPU platform.

### 31. [CPU] Fix underflow in FP8 AMX attention (#61329)

- **Commit:** `93de77c5ed7ecde1b92649318e95a1e1c45edf5e`
- **Author / Date:** Tianmu Li (2026-10-18)
- **File:** `csrc/cpu/cpu_attn_amx.hpp`
- **Backend:** `amx`
- **Notes:** CPU/AMX bugfix: fixes an underflow in the FP8 AMX attention path, which produced wrong scores for small values.

### 32. [CPU][Bugfix] Flatten >2-D activations in the AMX int8 W8A8 linear path (#61965)

- **Commit:** `42472f99036e647f72adbbd9e2517c79cfbbf409`
- **Author / Date:** Harshal Adhav (2026-10-19)
- **File:** `tests/kernels/quantization/test_scaled_mm_kernel_selection.py`
- **Backend:** `amx`
- **Notes:** CPU/AMX bugfix: flattens activations with more than 2 dimensions in the AMX INT8 W8A8 linear path, which otherwise mis-shaped the tile operands.

### 33. [CPU] Support FP16/BF16 persisted GDN state on AMX (#52191)

- **Commit:** `c6c33f2b1facdcf6ace0d2f241f20507c6cc8157`
- **Author / Date:** Tianmu Li (2026-08-31)
- **File:** `csrc/cpu/sgl-kernels/fla.cpp`
- **Backend:** `amx`
- **Notes:** CPU/AMX: supports FP16/BF16 persisted GDN state on AMX, so recurrent state stays in the low precision AMX can consume.

### 34. [XPU][1/N] Deprecate ipex and switch to vllm-xpu-kernels for xpu platform (#33379)

- **Commit:** `e10604480bb8177d563253194667ee9c1590e31a`
- **Author / Date:** Kunshang Ji (2026-02-03)
- **File:** `vllm/_ipex_ops.py`
- **Backend:** `ipex`
- **Notes:** XPU: deprecates the IPEX dependency and switches the Intel platform to the dedicated vllm-xpu-kernels package, moving XPU kernels out of IPEX.

### 35. [XPU][9/N] clean up existing ipex code/doc (#34111)

- **Commit:** `cb9574eb8528fca1ecd13ef4cb81cd30a643dbb9`
- **Author / Date:** Kunshang Ji (2026-02-11)
- **File:** `vllm/_xpu_ops.py`
- **Backend:** `ipex`
- **Notes:** XPU: cleans up the remaining IPEX code and documentation after the switch to vllm-xpu-kernels.

### 36. [XPU] Fix AWQ skipped layer detection in IPEX quantization (#29774)

- **Commit:** `f37e8938d26ad9c55d7bdef7098dfdba4204dd94`
- **Author / Date:** Fanli Lin (2025-12-01)
- **File:** `vllm/model_executor/layers/quantization/ipex_quant.py`
- **Backend:** `ipex`
- **Notes:** XPU bugfix: fixes AWQ skipped-layer detection inside the IPEX quantization path, so AWQ modules excluded from quantization were handled correctly.

### 37. [XPU] IPEX-optimized Punica Wrapper on XPU (#21703)

- **Commit:** `ec261b0291568750f86ccc74016e92e995f70f0f`
- **Author / Date:** Chaojun Zhang (2025-07-29)
- **File:** `vllm/lora/ops/ipex_ops/__init__.py`
- **Backend:** `ipex`
- **Notes:** XPU: uses the IPEX-optimized Punica wrapper for LoRA kernels on Intel GPUs.

### 38. [XPU] Enable custom routing functions in IPEX for Llama4 (#28004)

- **Commit:** `6e97eccf5dd5036e26d63141d2bc1a9ea17a2cc8`
- **Author / Date:** Frost Mitchell (2025-11-05)
- **File:** `vllm/model_executor/layers/fused_moe/layer.py`
- **Backend:** `ipex`
- **Notes:** XPU: enables custom routing functions in IPEX for Llama4 MoE, plugging vLLM's expert routing into IPEX's fused MoE kernel.

### 39. [XPU] upgrade torch & ipex 2.9 on XPU platform (#29307)

- **Commit:** `b8328b49fb9954575bd1d7b30b22bb626ee47624`
- **Author / Date:** Kunshang Ji (2025-11-25)
- **File:** `requirements/xpu.txt`
- **Backend:** `ipex`
- **Notes:** XPU: upgrades torch and IPEX to 2.9 on the Intel XPU platform.

