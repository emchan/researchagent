# Findings — tgi

Generated from [`findings.db`](../../findings.db) — 34 findings across 8 backends. See also [`findings.md`](../findings.md) (all projects) and [`findings.html`](../findings.html) (interactive).

## Summary table

| Backend | Findings | Latest commit (date) | Example |
|---|---:|---|---|
| `rocm` | 8 | `9c26b52940f6` (2025-04-07) | Use ROCM 6.3.1 (#3141) |
| `ipex` | 7 | `6624fec1f97c` (2025-08-19) | Some gptq case could not be handled by ipex. but could be handle by triton (#3298) |
| `xpu` | 6 | `6a2fa8354072` (2025-08-19) | XCCL for XPU (#3252) |
| `hpu` | 5 | `24c2bff65924` (2025-07-17) | Gaudi gptq gidx support (#3297) |
| `neuron` | 3 | `8801ba12cffc` (2025-08-26) | Optimum neuron 0.3.0 (#3308) |
| `cuda` | 3 | `c6071749db61` (2025-09-08) | Fix mask passed to flashinfer (#3324) |
| `oneapi` | 1 | `6685e8fcdaf7` (2024-12-06) | use oneapi 2024 docker image directly for xpu (#2793) |
| `cpu` | 1 | `80e7d98f8870` (2025-01-29) | Hotfixing intel-cpu (not sure how it was working before). (#2967) |
| **all** | **34** | | |

## Findings

### 1. Add fp8 kv cache for ROCm (#2856)

- **Commit:** `c20025dbf7708b953a4c39600a8569fe9d8f023b`
- **Author / Date:** Mohit Sharma (2025-01-17)
- **File:** `server/text_generation_server/layers/attention/kv_cache.py`
- **Backend:** `rocm`
- **Notes:** Adds an FP8 KV cache for ROCm, bringing 8-bit key/value caching to AMD GPUs.

### 2. Enable FP8 Per-Tensor Scales and Integrate Marlin/MoE Kernels Repo for ROCm (#2825)

- **Commit:** `e07acc7f68c6271ce675010ec607cca9449635c0`
- **Author / Date:** Mohit Sharma (2025-01-15)
- **File:** `server/text_generation_server/layers/attention/rocm.py`
- **Backend:** `rocm`
- **Notes:** Enables FP8 per-tensor scales and integrates the Marlin/MoE kernel repo for ROCm, porting quantized GEMM kernels to AMD.

### 3. Add Flash decoding kernel ROCm (#2855)

- **Commit:** `880ab9c2f344fe6b97e35dbf5bfbafc0a8736cb9`
- **Author / Date:** Mohit Sharma (2025-01-13)
- **File:** `server/text_generation_server/layers/attention/rocm.py`
- **Backend:** `rocm`
- **Notes:** Adds the flash-decoding kernel for ROCm, an AMD-native decode attention implementation.

### 4. Update vllm kernels for ROCM (#2826)

- **Commit:** `8f66d323d038dcac93d5f73f47cb44ab1da2ce17`
- **Author / Date:** Mohit Sharma (2024-12-18)
- **File:** `server/text_generation_server/layers/attention/rocm.py`
- **Backend:** `rocm`
- **Notes:** Updates the vLLM kernels package for ROCm, keeping the AMD attention/quantization kernels in sync.

### 5. Update moe-kernel to 0.8.2 for rocm (#2977)

- **Commit:** `c07a2cc82bdd41a81e16ed534b0c6a3fce56eb30`
- **Author / Date:** Mohit Sharma (2025-01-31)
- **File:** `Dockerfile_amd`
- **Backend:** `rocm`
- **Notes:** Updates moe-kernel to 0.8.2 for ROCm, the AMD expert-parallel MoE kernel build.

### 6. Fixing rocm gptq by using triton code too (renamed cuda into triton). (#2691)

- **Commit:** `cece8635f8ec9b89cabef2f056c07ec8de3b00d1`
- **Author / Date:** Nicolas Patry (2024-10-25)
- **File:** `server/text_generation_server/layers/gptq/__init__.py`
- **Backend:** `rocm`
- **Notes:** Fixes GPTQ on ROCm by using the Triton code path (renamed from cuda), so quantized weights work on AMD via Triton instead of CUDA kernels.

### 7. Use ROCM 6.3.1 (#3141)

- **Commit:** `9c26b52940f620e1228fced55b3892c43c9289fa`
- **Author / Date:** Mohit Sharma (2025-04-07)
- **File:** `Dockerfile_amd`
- **Backend:** `rocm`
- **Notes:** Moves the ROCm build to ROCm 6.3.1.

### 8. docs(README): supported hardware links TGI AMD GPUs (#2814)

- **Commit:** `f01f2fb6e7acc9836f4c80fb942bfb09f8a3041b`
- **Author / Date:** Guspan Tanadi (2024-12-12)
- **File:** `README.md`
- **Backend:** `rocm`
- **Notes:** Docs: adds AMD GPU supported-hardware links for TGI.

### 9. XCCL for XPU (#3252)

- **Commit:** `6a2fa8354072155ffeda4ccd67171b373fdea028`
- **Author / Date:** Wang, Yi (2025-08-19)
- **File:** `server/text_generation_server/utils/dist.py`
- **Backend:** `xpu`
- **Notes:** Adds XCCL (Intel's oneCCL-based collective) support for the XPU backend, replacing NCCL on Intel GPUs.

### 10. xpu lora support (#3232)

- **Commit:** `f6005d6813f54e35a49ffba1a3fb7ba35404fa77`
- **Author / Date:** Wang, Yi (2025-07-02)
- **File:** `server/text_generation_server/adapters/lora.py`
- **Backend:** `xpu`
- **Notes:** Adds LoRA support on XPU (Intel GPUs).

### 11. use oneapi 2024 docker image directly for xpu (#2793)

- **Commit:** `6685e8fcdaf7ca2fb4f81f1c5efbcd5864fae1dd`
- **Author / Date:** Wang, Yi (2024-12-06)
- **File:** `Dockerfile_intel`
- **Backend:** `oneapi`
- **Notes:** Uses the oneAPI 2024 Docker image directly for the XPU build, standardizing the SYCL/oneAPI toolchain.

### 12. add xpu triton in dockerfile, or will show "Could not import Flash At… (#2702)

- **Commit:** `46aeb0860dae0c5a1e5990dff50f8d381fddce61`
- **Author / Date:** Wang, Yi (2024-10-30)
- **File:** `Dockerfile_intel`
- **Backend:** `xpu`
- **Notes:** Adds XPU Triton in the Dockerfile; without it FlashAttention import fails on Intel GPUs.

### 13. xpu 2.6 update (#3051)

- **Commit:** `0b3e3db043e0373f97efe893218bada171708889`
- **Author / Date:** Wang, Yi (2025-03-17)
- **File:** `server/text_generation_server/utils/import_utils.py`
- **Backend:** `xpu`
- **Notes:** Updates the XPU stack to torch 2.6 for Intel GPU support.

### 14. update ipex xpu to fix issue in ARC770 (#2884)

- **Commit:** `afb6c728d8df41d3552395b64d5743133d56db93`
- **Author / Date:** Wang, Yi (2025-01-09)
- **File:** `Dockerfile_intel`
- **Backend:** `ipex`
- **Notes:** Updates IPEX/XPU to fix an issue on the Intel Arc A770, an IPEX-dependent GPU bug fix.

### 15. Flash decoding kernel adding and prefill-chunking and prefix caching enabling in intel cpu/xpu (#2815)

- **Commit:** `885144166f8e73d34e61d49147518f2755458d46`
- **Author / Date:** Wang, Yi (2025-01-17)
- **File:** `launcher/src/main.rs`
- **Backend:** `xpu`
- **Notes:** Adds the flash-decoding kernel, prefill chunking and prefix caching for Intel CPU/XPU.

### 16. Hotfixing intel-cpu (not sure how it was working before). (#2967)

- **Commit:** `80e7d98f8870364f60e57b66688581d54ea18c65`
- **Author / Date:** Nicolas Patry (2025-01-29)
- **File:** `server/text_generation_server/layers/moe/fp8.py`
- **Backend:** `cpu`
- **Notes:** Hotfixes the Intel CPU backend (device detection/inference regression).

### 17. fix Qwen VL break in intel platform (#3002)

- **Commit:** `76bcb4948dbfc2244d27ab76a9c759e52be2feec`
- **Author / Date:** Wang, Yi (2025-02-12)
- **File:** `server/text_generation_server/layers/rotary.py`
- **Backend:** `xpu`
- **Notes:** Bugfix: fixes Qwen-VL breaking on the Intel platform.

### 18. IPEX support FP8 kvcache/softcap/slidingwindow (#3144)

- **Commit:** `51a0b9d11c27b4a80c185d7f8333c0a63f54f6fd`
- **Author / Date:** Wang, Yi (2025-05-06)
- **File:** `server/text_generation_server/layers/attention/ipex.py`
- **Backend:** `ipex`
- **Notes:** IPEX: supports FP8 KV cache, softcap and sliding-window attention through the Intel Extension for PyTorch.

### 19. Gaudi: clean cuda/rocm code in hpu backend, enable flat_hpu (#3113)

- **Commit:** `d62c941c563c5aa31d178c5b6f60caf898ec085e`
- **Author / Date:** Wang, Yi (2025-04-14)
- **File:** `backends/gaudi/server/text_generation_server/cli.py`
- **Backend:** `hpu`
- **Notes:** Gaudi: cleans CUDA/ROCm code out of the HPU backend and enables flat_hpu, making the Habana path independent of CUDA sources.

### 20. [gaudi] Deepseek v2 mla and add ep to unquantized moe (#3287)

- **Commit:** `ebb26f0ccd8eb8a9d2defa7ba8acbd6c1d3401ae`
- **Author / Date:** Wang, Yi (2025-07-07)
- **File:** `backends/gaudi/server/text_generation_server/layers/moe/fp8.py`
- **Backend:** `hpu`
- **Notes:** Gaudi: adds DeepSeek-V2 MLA and expert parallelism for the unquantized MoE on HPU.

### 21. Gaudi gptq gidx support (#3297)

- **Commit:** `24c2bff65924801ddf90fa24fcc72752d4f45538`
- **Author / Date:** Wang, Yi (2025-07-17)
- **File:** `backends/gaudi/server/text_generation_server/layers/gptq/hpu.py`
- **Backend:** `hpu`
- **Notes:** Gaudi: adds GPTQ GIDX (Habana quantized GEMM) support.

### 22. [gaudi] Perf optimization (#3256)

- **Commit:** `839477670aed6498c74b785585ad321ef5f7b3c7`
- **Author / Date:** Wang, Yi (2025-06-11)
- **File:** `backends/gaudi/server/text_generation_server/layers/attention/__init__.py`
- **Backend:** `hpu`
- **Notes:** Gaudi: perf optimization for HPU serving (kernel/graph level).

### 23. Optimum neuron 0.3.0 (#3308)

- **Commit:** `8801ba12cffcb57cd8a6f4af6a343059a1a92353`
- **Author / Date:** Alvaro Moran (2025-08-26)
- **File:** `integration-tests/neuron/test_generate.py`
- **Backend:** `neuron`
- **Notes:** Bumps Optimum-Neuron to 0.3.0 for AWS Trainium support.

### 24. Neuron backend fix and patch version 3.3.4 (#3273)

- **Commit:** `238fbd4d5054a8fa9f98e01ebbb8c33b73c0034f`
- **Author / Date:** David Corvoysier (2025-06-19)
- **File:** `backends/neuron/server/text_generation_server/generator.py`
- **Backend:** `neuron`
- **Notes:** Neuron backend fix plus a patch release, correcting Trainium inference behavior.

### 25. Fix mask passed to flashinfer (#3324)

- **Commit:** `c6071749db61208dc22f658689f37f4eb803bde6`
- **Author / Date:** Daniël de Kok (2025-09-08)
- **File:** `server/text_generation_server/layers/attention/flashinfer.py`
- **Backend:** `cuda`
- **Notes:** Bugfix: fixes the attention mask passed to FlashInfer.

### 26. Support flashinfer for Gemma3 prefill (#3167)

- **Commit:** `84ab88d84343fabef2baa89885e9efb55907f75e`
- **Author / Date:** Daniël de Kok (2025-04-17)
- **File:** `server/text_generation_server/models/flash_causal_lm.py`
- **Backend:** `cuda`
- **Notes:** Supports FlashInfer for Gemma 3 prefill, using FlashInfer kernels on CUDA.

### 27. flashinfer: switch to plan API (#2904)

- **Commit:** `630f198624b6c405e5fcfb7f08f7f308026f68cd`
- **Author / Date:** Daniël de Kok (2025-01-17)
- **File:** `server/text_generation_server/layers/attention/cuda.py`
- **Backend:** `cuda`
- **Notes:** Switches FlashInfer to the new plan API, updating CUDA graph-friendly kernel planning.

### 28. add ipex moe implementation to support Mixtral and PhiMoe (#2707)

- **Commit:** `a5ecd6e586d94ecac46a814e23c7fa7cfd518c21`
- **Author / Date:** Wang, Yi (2024-11-19)
- **File:** `server/text_generation_server/models/__init__.py`
- **Backend:** `ipex`
- **Notes:** Adds an IPEX (Intel Extension for PyTorch) MoE implementation so Mixtral and Phi-MoE run on Intel CPU/XPU through IPEX kernels.

### 29. transformers flash llm/vlm enabling in ipex (#3152)

- **Commit:** `459fbdebe3bfc055bb71ad0913a498e93f30ebe1`
- **Author / Date:** Wang, Yi (2025-04-15)
- **File:** `server/text_generation_server/utils/dist.py`
- **Backend:** `ipex`
- **Notes:** Enables the Transformers flash-LLM / flash-VLM paths under IPEX, so IPEX-served models use the fused attention implementations.

### 30. Some gptq case could not be handled by ipex. but could be handle by triton (#3298)

- **Commit:** `6624fec1f97c7dfa4b81fc4bbe871fa686676637`
- **Author / Date:** Wang, Yi (2025-08-19)
- **File:** `server/text_generation_server/layers/gptq/__init__.py`
- **Backend:** `ipex`
- **Notes:** Falls back to Triton for GPTQ cases IPEX cannot handle, a workaround for IPEX quantization-kernel gaps on Intel.

### 31. upgrade ipex cpu to fix coredump in tiiuae/falcon-7b-instruct (pageat… (#2778)

- **Commit:** `892a26e5493f4793c232bae67bc0401ff123bac0`
- **Author / Date:** Wang, Yi (2024-11-26)
- **File:** `Dockerfile_intel`
- **Backend:** `ipex`
- **Notes:** Upgrades the IPEX CPU stack to fix a coredump when serving tiiuae/falcon-7b-instruct with paged attention.

### 32. update ipex and torch to 2.6 for cpu (#3039)

- **Commit:** `feaa2477b74d3abc03fae7c7251cc94a46d10bd8`
- **Author / Date:** Wang, Yi (2025-02-20)
- **File:** `Dockerfile_intel`
- **Backend:** `ipex`
- **Notes:** Updates IPEX and torch to 2.6 for the CPU backend, keeping the Intel path on a supported IPEX release.

### 33. Bump neuron SDK version (#3260)

- **Commit:** `79183d164728f080e1a571b7ff1f58bd0ed840b0`
- **Author / Date:** David Corvoysier (2025-06-10)
- **File:** `backends/neuron/tgi_entry_point.py`
- **Backend:** `neuron`
- **Notes:** Bumps the Neuron SDK version for AWS Trainium serving.

### 34. [gaudi] Refine rope memory, do not need to keep sin/cos cache per layer (#3274)

- **Commit:** `719907410b0fc71fad4ca7c36f76b2cf4ad7cb64`
- **Author / Date:** Wang, Yi (2025-06-23)
- **File:** `backends/gaudi/server/text_generation_server/layers/rotary.py`
- **Backend:** `hpu`
- **Notes:** Gaudi: refines RoPE memory handling by dropping the per-layer sin/cos cache, a memory-reduction change on the Intel Habana backend.

