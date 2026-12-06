# Findings — sglang

Generated from [`findings.db`](../../findings.db) — 34 findings across 7 backends. See also [`findings.md`](../findings.md) (all projects) and [`findings.html`](../findings.html) (interactive).

## Summary table

| Backend | Findings | Latest commit (date) | Example |
|---|---:|---|---|
| `rocm` | 10 | `be59d5659e8f` (2026-12-01) | [Feat] [AMD] inkling2: Support deterministic inference on MI35x (#54044) |
| `cuda` | 6 | `21ef22b439ad` (2026-11-30) | [Perf] diffusion: Replay multi-event Hy-Nomas video generation with Breakable CUDA Graph ( |
| `amx` | 6 | `fad376d3ee58` (2026-08-13) | [CPU][QUANT] add amx cpu support for auto-round (#29593) |
| `musa` | 5 | `724e23c951cf` (2026-12-01) | [Feat] [MUSA] fa3: Add the full backend implementation (#46834) |
| `xpu` | 3 | `9f944e00e4fc` (2026-11-30) | [Fix] [XPU] graph: make sgl-kernel scratchpads graph-safe with shared workspace and dual c |
| `npu` | 2 | `51b06ff44fea` (2026-11-30) | [Feat] [NPU] dsa: Support RoPE0 C8 KV cache for GLM-5.3 Flash (#52774) |
| `cpu` | 2 | `36dfb751a17e` (2026-11-30) | [Perf] [Intel] cpu-kernels: Add L2 dequant cache for INT4 GEMM/MoE, optimize MoE block ali |
| **all** | **34** | | |

## Findings

### 1. [Feat] [AMD] inkling2: Support deterministic inference on MI35x (#54044)

- **Commit:** `be59d5659e8fbdea5bca75b4235db90dd409cf30`
- **Author / Date:** Kevin Mi (2026-12-01)
- **File:** `python/sglang/kernels/ops/attention/extend_attention.py`
- **Backend:** `rocm`
- **Notes:** AMD: adds deterministic inference support on MI35x (gfx950), keeping batch-invariant numerics on AMD accelerators.

### 2. [Feat] [AMD] diffusion: Use aiter's TDM GEMM for BF16/FP16 linears on gfx1250 (#51155)

- **Commit:** `c20a2390843ae2632a47a350fb33311de7229e9a`
- **Author / Date:** jacky.cheng (2026-12-01)
- **File:** `python/sglang/multimodal_gen/runtime/layers/linear.py`
- **Backend:** `rocm`
- **Notes:** AMD: uses AITER's TDM (tensor data mover) GEMM for BF16/FP16 linears on gfx1250, an AMD-native GEMM path.

### 3. [Fix] [AMD] attention: Default deterministic inference to Triton on HIP (#48083)

- **Commit:** `6ab2301a23a1b49749629d3489b208cfbd1c423b`
- **Author / Date:** Xinyu Jiang (2026-11-30)
- **File:** `python/sglang/srt/arg_groups/overrides.py`
- **Backend:** `rocm`
- **Notes:** AMD: attention defaults deterministic inference to the Triton path on HIP, avoiding non-deterministic AMD kernels.

### 4. [Fix] [AMD] deterministic: Run block-FP8 linears through Triton on ROCm (#47412)

- **Commit:** `c2e95cec0db0f9ee067357f30341c2df62f745ca`
- **Author / Date:** Aarne Talman (2026-12-01)
- **File:** `python/sglang/srt/layers/quantization/compressed_tensors/schemes/compressed_tensors_w8a8_fp8.py`
- **Backend:** `rocm`
- **Notes:** AMD: runs block-FP8 linear layers through Triton on ROCm instead of the CUDA-only CUTLASS path.

### 5. [Fix] [AMD] diffusion: Enable MiniMax-H3 on MI355X by skipping the AITER tail-split attention path for non-power-of-two head dims (#53520)

- **Commit:** `8173848ed45893a1a65d6aab5e2ff6bbfb2fbc4c`
- **Author / Date:** jacky.cheng (2026-12-01)
- **File:** `python/sglang/multimodal_gen/runtime/layers/attention/backends/aiter.py`
- **Backend:** `rocm`
- **Notes:** AMD bugfix: enables MiniMax-H3 on MI355X by skipping the AITER tail-split attention path for non-power-of-two head dims.

### 6. [Fix] [AMD] inkling2: Read the full sliding window in ROCm decode (#54027)

- **Commit:** `bc9968e1bd53f7b8538bd3185770a3cb32af7a33`
- **Author / Date:** Kevin Mi (2026-11-30)
- **File:** `python/sglang/srt/layers/attention/triton_backend_hip.py`
- **Backend:** `rocm`
- **Notes:** AMD bugfix: Inkling-2 reads the full sliding window during ROCm decode, fixing incorrect attention windows on HIP.

### 7. [Perf] [AMD] spec: Sort-free top-p and many-row softmax for HIP verify (#46808)

- **Commit:** `ee36913c18c8c1ec5c2e57858cce38de82896c14`
- **Author / Date:** Jacob0226 (2026-11-29)
- **File:** `python/sglang/kernels/ops/sampling/renorm_triton.py`
- **Backend:** `rocm`
- **Notes:** AMD perf: adds sort-free top-p and many-row softmax kernels for HIP speculative-decode verification.

### 8. [Perf] [AMD] Qwen3.5/Qwen3.8: Opt-in AITER FlyDSL causal conv1d prefill (#41879)

- **Commit:** `64085326d5777d5471b9f3740404b752ad09a7b8`
- **Author / Date:** Nikolai (2026-11-30)
- **File:** `python/sglang/kernels/ops/mamba/__init__.py`
- **Backend:** `rocm`
- **Notes:** AMD perf: opts into the AITER FlyDSL causal conv1d prefill kernel for Qwen3.5/3.8 on AMD.

### 9. [Fix] [AMD] monokernels: Skip the target's capture check on a draft model's graph captures (#53137)

- **Commit:** `91ba4d8d10d255c2982f8fc8ad1df33daf583b48`
- **Author / Date:** ChangLiu0709 (2026-11-30)
- **File:** `python/sglang/srt/kernel_plugins/amd/binding.py`
- **Backend:** `rocm`
- **Notes:** AMD bugfix: monokernels skip the target's graph-capture check when a draft model captures graphs, fixing HIP CUDA-graph capture failures in speculative decoding.

### 10. [Chore] [AMD] docker: Build Triton 3.9 and uTLX for gfx1250-rocm1010 (#54151)

- **Commit:** `778434af9e3aed9216573cc9b03802cd1f0ca3d9`
- **Author / Date:** YC Yen-Ching Tseng (2026-12-01)
- **File:** `docker/rocm.Dockerfile`
- **Backend:** `rocm`
- **Notes:** AMD infra: builds Triton 3.9 and uTLX for gfx1250 / ROCm 10.10 in the AMD docker image.

### 11. [Feat] [MUSA] fa3: Add the full backend implementation (#46834)

- **Commit:** `724e23c951cf0f2280c8e0df48baee8f8c9c0212`
- **Author / Date:** ori (2026-12-01)
- **File:** `python/sglang/srt/hardware_backend/musa/attention/flashattention_backend.py`
- **Backend:** `musa`
- **Notes:** MUSA (Moore Threads): adds the full FlashAttention-3 backend implementation for MUSA GPUs, a non-CUDA vendor attention backend.

### 12. [Fix] [MUSA] fa3: Match the parent forward signatures and read disable_chunked_prefix_cache via get_schedule (#54315)

- **Commit:** `a863ea5e206949642ea42a61e12d79a963d40dbb`
- **Author / Date:** Shangming Cai (2026-11-30)
- **File:** `python/sglang/srt/hardware_backend/musa/attention/flashattention_backend.py`
- **Backend:** `musa`
- **Notes:** MUSA bugfix: aligns the MUSA FA3 forward signatures with the parent backend and reads disable_chunked_prefix_cache via get_schedule.

### 13. [Feat] [MUSA] breakable: Support portable capture status (#47034)

- **Commit:** `0580e941eff5b491a91fe878a82921ac9371941e`
- **Author / Date:** Ying_Zhou (2026-10-30)
- **File:** `python/sglang/srt/model_executor/runner_backend_utils/breakable_cuda_graph/breakable_cuda_graph.py`
- **Backend:** `musa`
- **Notes:** MUSA: breakable CUDA-graph capture reports portable capture status so graph capture/replay works on Moore Threads GPUs.

### 14. [Bugfix] Preserve available host memory for integrated MUSA devices (#43398)

- **Commit:** `cd8ed1bb551f1e649db1291645423c7eda37c2b7`
- **Author / Date:** adenzhou1350 (2026-10-12)
- **File:** `python/sglang/srt/utils/common.py`
- **Backend:** `musa`
- **Notes:** Bugfix: preserves available host memory on integrated MUSA devices, where device and host memory are shared (iGPU/unified-memory accounting fix).

### 15. [Feat] [NPU] dsa: Support RoPE0 C8 KV cache for GLM-5.3 Flash (#52774)

- **Commit:** `51b06ff44fea87f80bc292928d597c4738df79fc`
- **Author / Date:** Peng Xingchen (2026-11-30)
- **File:** `python/sglang/srt/arg_groups/kv_cache_hook.py`
- **Backend:** `npu`
- **Notes:** NPU (Ascend): supports RoPE0 C8 KV cache for GLM-5.3 Flash, adding a Huawei Ascend KV-cache layout.

### 16. [Fix] [NPU] kimi-k3: Fix graph capture with shared-expert overlap (#53214)

- **Commit:** `043438926d1bdd6acf072b4cad8098c7a93900be`
- **Author / Date:** hanwlax (2026-11-27)
- **File:** `python/sglang/srt/models/kimi_k3.py`
- **Backend:** `npu`
- **Notes:** NPU bugfix: Kimi-K3 graph capture works with shared-expert overlap on Ascend, fixing an NPU capture failure.

### 17. [Fix] [XPU] graph: make sgl-kernel scratchpads graph-safe with shared workspace and dual compatibility (#50900)

- **Commit:** `9f944e00e4fc2f8e3c737041cb07cc32b8db5114`
- **Author / Date:** Cao E (2026-11-30)
- **File:** `python/sglang/srt/hardware_backend/xpu/graph_runner/xpu_full_graph_backend.py`
- **Backend:** `xpu`
- **Notes:** XPU bugfix: makes sgl-kernel scratchpads graph-safe with a shared workspace and dual compatibility, fixing Intel GPU CUDA/SYCL-graph capture.

### 18. [Fix] [XPU] compressed-tensors: Support W8A8 int8 on XPU and quantize Whisper MLP linears. (#48353)

- **Commit:** `923a8b5d1b373f6ad3fcc4278d8d25af08f00d24`
- **Author / Date:** Rohit Kumar Singh (2026-11-20)
- **File:** `python/sglang/kernels/ops/gemm/__init__.py`
- **Backend:** `xpu`
- **Notes:** XPU: supports W8A8 INT8 compressed-tensors on Intel GPUs and quantizes Whisper MLP linears.

### 19. [Feat] [Intel] lora: Add intel_xpu LoRA backend (#44769)

- **Commit:** `457cfa33e88efd2e0094cd9587379847e543886a`
- **Author / Date:** srujan-thomdapu (2026-11-18)
- **File:** `python/sglang/srt/arg_groups/choices.py`
- **Backend:** `xpu`
- **Notes:** Intel: adds an intel_xpu LoRA backend so adapter merging runs on Intel GPUs.

### 20. [Perf] [Intel] cpu-kernels: Add L2 dequant cache for INT4 GEMM/MoE, optimize MoE block align, and split MXFP4 kernels (#53508)

- **Commit:** `36dfb751a17e4128c6aa597572104506a6a8d1ee`
- **Author / Date:** Ma Mingfei (2026-11-30)
- **File:** `test/registered/cpu/test_moe.py`
- **Backend:** `cpu`
- **Notes:** Intel CPU: adds an L2 dequant cache for INT4 GEMM/MoE, optimizes MoE block alignment, and splits MXFP4 kernels for Xeon CPU inference.

### 21. [Perf] [Intel] dp: Routes all_gather_into_tensor and reduce_scatter_tensor to shm kernels (#41521)

- **Commit:** `435ee288edbda6d4522ff2bae2fe33f82a3fd1ea`
- **Author / Date:** Chunyuan WU (2026-11-17)
- **File:** `python/sglang/kernels/aot/csrc/cpu/interface.cpp`
- **Backend:** `cpu`
- **Notes:** Intel CPU: routes all_gather_into_tensor and reduce_scatter_tensor to shared-memory kernels for data-parallel CPU inference.

### 22. [Perf] diffusion: Replay multi-event Hy-Nomas video generation with Breakable CUDA Graph (#53939)

- **Commit:** `21ef22b439ad573d7c0ead8cd38dc6b8bfdcb179`
- **Author / Date:** Xiaoyu Zhang (2026-11-30)
- **File:** `python/sglang/multimodal_gen/runtime/models/dits/nomas_graph.py`
- **Backend:** `cuda`
- **Notes:** Perf: replays multi-event Hy-Nomas video generation with Breakable CUDA Graph, capturing denoising loops as replayable graphs.

### 23. [Perf] beam-search: Replay all-beam decode batches as CUDA graphs (#53659)

- **Commit:** `c9baed35b175c59baed6602e26431fa4dc3205c0`
- **Author / Date:** Liangsheng Yin (2026-11-27)
- **File:** `python/sglang/srt/beam_search/beam_decode_cuda_graph_runner.py`
- **Backend:** `cuda`
- **Notes:** Perf: replays all-beam decode batches as CUDA graphs in beam search, removing per-step launch overhead.

### 24. [Feat] [NVIDIA] cuda-graph: Prefill CUDA graphs for FlashInfer CuTe DSL MoE and MegaMoE (#50684)

- **Commit:** `0f3159a683fec1bd496043c84cfbf33e3b9f2858`
- **Author / Date:** Ziang Li (2026-11-20)
- **File:** `python/sglang/srt/arg_groups/cuda_graph_hook.py`
- **Backend:** `cuda`
- **Notes:** Feature: prefill CUDA graphs for FlashInfer CuTe-DSL MoE and MegaMoE, extending graph capture to prefill-sized batches.

### 25. [Fix] qsa: Keep the sparse-attention scratch that CUDA graphs were captured with alive after a larger eager batch (#53163)

- **Commit:** `b7df0693ff5c749d282b76d3a083f4d5036b0f66`
- **Author / Date:** YAMY (2026-11-28)
- **File:** `python/sglang/srt/layers/attention/qwen_sparse_attn_backend.py`
- **Backend:** `cuda`
- **Notes:** Bugfix: keeps the sparse-attention scratch buffers that CUDA graphs were captured with alive after a larger eager batch, preventing graph replay on freed memory.

### 26. [Feat] [NVIDIA] hicache: Default to buffer_only staging on GPUs that share host memory (#51958)

- **Commit:** `9998c0155238a3c24a95b1083212be4c61d32853`
- **Author / Date:** Serge Panev (2026-11-29)
- **File:** `python/sglang/srt/arg_groups/fields/memory.py`
- **Backend:** `cuda`
- **Notes:** HiCache: defaults to buffer_only staging on GPUs that share host memory (integrated/UMA devices), avoiding double allocation of the host KV staging area.

### 27. [Perf] cp: Upload zigzag CP metadata with one pinned non-blocking copy (#47576)

- **Commit:** `2d03ffcdf29584165f98781d0aececa6526f3835`
- **Author / Date:** garry569 (2026-11-25)
- **File:** `python/sglang/srt/layers/cp/utils.py`
- **Backend:** `cuda`
- **Notes:** Perf: uploads zigzag context-parallel metadata with a single pinned non-blocking host->device copy instead of per-field transfers.

### 28. [CPU] Implement MXFP4 Gemm kernels for intel AMX to support GPT OSS series. (#14385)

- **Commit:** `af62bd94868b60c4254c1c0b8b4fc3137900820b`
- **Author / Date:** Ma Mingfei (2026-03-30)
- **File:** `sgl-kernel/csrc/cpu/common.h`
- **Backend:** `amx`
- **Notes:** CPU/AMX: implements MXFP4 GEMM kernels on Intel AMX to support the GPT-OSS model family, using AMX tile ops for microscaling FP4.

### 29. [CPU] Explicitly enable AVX512 & AMX instruction set (#26145)

- **Commit:** `512bfbb1e113044440a478507396b952cb2fff04`
- **Author / Date:** Zaili Wang (2026-06-03)
- **File:** `sgl-kernel/csrc/cpu/CMakeLists.txt`
- **Backend:** `amx`
- **Notes:** CPU: explicitly enables AVX512 and AMX instruction sets in the build, ensuring the AMX kernels are actually generated.

### 30. Fix AMX GQA extend attention (#25180)

- **Commit:** `5147de26e4ea6b18a656a8250b27e87bb40bf032`
- **Author / Date:** miamiaoxyz (2026-05-18)
- **File:** `sgl-kernel/csrc/cpu/flash_attn.h`
- **Backend:** `amx`
- **Notes:** Bugfix: fixes the AMX GQA extend-attention path, correcting grouped-query attention on Intel CPUs.

### 31. [Diffusion][CPU] Adding AMX optimizations for CPU platform (#28527)

- **Commit:** `177c048c68b38930a675fac1e0b860b4c668b95f`
- **Author / Date:** jianan-gu (2026-07-09)
- **File:** `python/sglang/multimodal_gen/runtime/layers/attention/backends/amx_attn.py`
- **Backend:** `amx`
- **Notes:** CPU/AMX: adds AMX optimizations for the diffusion pipeline on Intel CPU platforms.

### 32. [Diffusion] Revert CPU AMX optimizations (#30716)

- **Commit:** `5ce5e1ee3efe934d9737d382e410165381572af8`
- **Author / Date:** Mick (2026-07-10)
- **File:** `python/sglang/multimodal_gen/runtime/platforms/cpu.py`
- **Backend:** `amx`
- **Notes:** Reverts the CPU AMX diffusion optimizations (a regression rollback in the AMX path).

### 33. [CPU][QUANT] add amx cpu support for auto-round (#29593)

- **Commit:** `fad376d3ee5807cd5412a1ebb1e24b53dad99dff`
- **Author / Date:** Weiwei (2026-08-13)
- **File:** `python/sglang/srt/layers/amx_utils.py`
- **Backend:** `amx`
- **Notes:** CPU/QUANT: adds AMX CPU support for auto-round quantized models.

### 34. [Fix] [MUSA] sgl-kernel: Restore the MUSA AOT wheel build (#50486)

- **Commit:** `d08d15985b731db38824d7297b37cf1265e030b1`
- **Author / Date:** R0CKSTAR (2026-11-17)
- **File:** `python/sglang/kernels/aot/setup_musa.py`
- **Backend:** `musa`
- **Notes:** MUSA bugfix: restores the MUSA AOT wheel build for sgl-kernel (Moore Threads packaging).

