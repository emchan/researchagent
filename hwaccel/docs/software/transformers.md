# Findings — transformers

Generated from [`findings.db`](../../findings.db) — 26 findings across 10 backends. See also [`findings.md`](../findings.md) (all projects) and [`findings.html`](../findings.html) (interactive).

## Summary table

| Backend | Findings | Latest commit (date) | Example |
|---|---:|---|---|
| `rocm` | 6 | `87cccf702171` (2026-11-30) | [kernels] Use the deformable attention hub kernel on ROCm (#51488) |
| `metal` | 4 | `8dccc94cdeb8` (2026-11-30) | [MPS] Keep grouped_mm for MoE decode on MPS with torch>=2.15 (#51486) |
| `xpu` | 4 | `04925af08a72` (2026-11-27) | fix some numeric issue for CB on XPU test cases (#51168) |
| `ipex` | 4 | `683c3e9f3e0c` (2026-02-03) | remove ipex and ccl for xpu and cpu (#42852) |
| `cuda` | 3 | `dd623c8cf785` (2026-11-20) | Fix flaky DeepseekV32 / Whisper / HiggsAudioV2 CUDA graph capture failures (GC inside the  |
| `cpu` | 1 | `4d9ef623e3b0` (2026-11-20) | Fix Intel CPU Dockerfile: pin kernels via transformers[kernels] and drop KMP_AFFINITY (#50 |
| `openvino` | 1 | `72b487d15849` (2026-11-06) | OpenVINO exporter: let OpenVINO fuse attention, RoPE, the KV cache and compressed matmuls  |
| `onnx` | 1 | `4738c5d79547` (2026-11-17) | Exporters: ONNX, OpenVINO and ExecuTorch programs load without trust_remote_code (#50886) |
| `neuron` | 1 | `26754696fdbc` (2026-11-02) | [Trainer] Compile with static shapes when the backend is neuron (#49617) |
| `tpu` | 1 | `92b21f8daa4b` (2026-11-06) | [distributed - TPU] Fix tied-weight comparisons on TPUs when using TP (#50406) |
| **all** | **26** | | |

## Findings

### 1. feat: add rocm entries to hub kernels mapping (#50980)

- **Commit:** `9ffd1f50a1fe13183d435ff60cb4b92777cc417e`
- **Author / Date:** drbh (2026-11-24)
- **File:** `src/transformers/integrations/hub_kernels.py`
- **Backend:** `rocm`
- **Notes:** Adds ROCm entries to the hub-kernels mapping so pretrained kernels resolve to AMD-built variants instead of only CUDA wheels.

### 2. [kernels] Use the deformable attention hub kernel on ROCm (#51488)

- **Commit:** `87cccf702171ac658992bd6611f9cb46f70e8ce6`
- **Author / Date:** Kashif Rasul (2026-11-30)
- **File:** `src/transformers/integrations/hub_kernels.py`
- **Backend:** `rocm`
- **Notes:** Uses the deformable-attention hub kernel on ROCm, enabling that attention op on AMD GPUs.

### 3. Reject ROCm in the SonicMoE loader (#51187)

- **Commit:** `ab014e21c5ef145b190ed475ace3c314721266e8`
- **Author / Date:** Kashif Rasul (2026-11-24)
- **File:** `src/transformers/integrations/sonicmoe.py`
- **Backend:** `rocm`
- **Notes:** Rejects ROCm in the SonicMoE loader, since the MoE kernel is CUDA-only — prevents a confusing build/dispatch failure on AMD.

### 4. AMD CI: Strix Halo (gfx1151) scheduled CI on the MI300 pattern (#51228)

- **Commit:** `b76050fd0947af5833a9f89a0d9481d0b88e67ef`
- **Author / Date:** BADAOUI Abdennacer (2026-11-26)
- **File:** `utils/collated_reports.py`
- **Backend:** `rocm`
- **Notes:** AMD CI: adds scheduled CI for Strix Halo (gfx1151) APUs on the MI300 job pattern, covering AMD integrated graphics.

### 5. [AMD CI] Pin the ROCm 10.1 flash-attn wheel (#51293)

- **Commit:** `8f5d1f1a8cf80659f82c2746acc0eb3018b019b2`
- **Author / Date:** BADAOUI Abdennacer (2026-11-26)
- **File:** `tests/models/mistral3/test_modeling_mistral3.py`
- **Backend:** `rocm`
- **Notes:** AMD CI: pins the ROCm 10.1 flash-attn wheel so AMD CI uses the correct prebuilt attention kernel.

### 6. AMD Strix Halo CI: report to production channel + dataset (#51331)

- **Commit:** `cb5db81bd35e687c4d422c091007da20ba0c5bb6`
- **Author / Date:** BADAOUI Abdennacer (2026-11-26)
- **File:** `.github/workflows/self-scheduled-amd-strix-halo-caller.yml`
- **Backend:** `rocm`
- **Notes:** AMD CI: reports Strix Halo results to the production channel, extending CI coverage to AMD APU hardware.

### 7. [MPS] Keep grouped_mm for MoE decode on MPS with torch>=2.15 (#51486)

- **Commit:** `8dccc94cdeb850c293c75663b6fb57ea4ea8441e`
- **Author / Date:** Irakli Salia (2026-11-30)
- **File:** `src/transformers/generation/utils.py`
- **Backend:** `metal`
- **Notes:** MPS: keeps grouped_mm for MoE decode on Apple GPUs with torch >= 2.15 instead of falling back to a slower loop.

### 8. [CB] Disable streams on MPS to fix continuous batching with torch 2.15 (#50404)

- **Commit:** `2ffebc8c37cabaa20d1a310cb2952c9e35b96e83`
- **Author / Date:** Irakli Salia (2026-11-05)
- **File:** `src/transformers/generation/continuous_batching/utils.py`
- **Backend:** `metal`
- **Notes:** MPS bugfix: disables CUDA-style streams on MPS to fix continuous batching with torch 2.15 on Apple Silicon.

### 9. Fix the MPS RMSNorm hub kernel repo id (#50714)

- **Commit:** `c748111b3bb4d97df452f0fe60e63c480beb6fe6`
- **Author / Date:** Tarek Ziade (2026-11-13)
- **File:** `src/transformers/integrations/hub_kernels.py`
- **Backend:** `metal`
- **Notes:** Bugfix: corrects the MPS RMSNorm hub-kernel repository id so the Metal RMSNorm kernel actually resolves.

### 10. Fix generate for mps and encoder-decoder models (#51032)

- **Commit:** `9e94e2adc6058af330ff31edc7e4d71f8966f58c`
- **Author / Date:** Cyril Vallez (2026-11-20)
- **File:** `src/transformers/generation/utils.py`
- **Backend:** `metal`
- **Notes:** Bugfix: fixes generate() for MPS with encoder-decoder models, a Metal-device correctness issue.

### 11. Fix failing integration tests on Intel XPU (Arc Pro B60) (#49846)

- **Commit:** `6155c41289dd2553e55c59e1e387b41566f87ce6`
- **Author / Date:** jiqing-feng (2026-11-20)
- **File:** `tests/models/deepseek_v2/test_modeling_deepseek_v2.py`
- **Backend:** `xpu`
- **Notes:** Bugfix: fixes failing integration tests on Intel XPU (Arc Pro B60), keeping the Intel GPU path green.

### 12. fix some numeric issue for CB on XPU test cases (#51168)

- **Commit:** `04925af08a729b479998d6ad57886a748d51d878`
- **Author / Date:** kaixuanliu (2026-11-27)
- **File:** `tests/generation/test_continuous_batching.py`
- **Backend:** `xpu`
- **Notes:** Bugfix: fixes numeric issues for continuous batching on XPU test cases on Intel GPUs.

### 13. add or update xpu expectations for 4 models tests (#51363)

- **Commit:** `1c9278519d5e6fcc1d13044bed63e4ab3448be28`
- **Author / Date:** kaixuanliu (2026-11-27)
- **File:** `tests/models/dots3_note/test_feature_extraction_dots3_note.py`
- **Backend:** `xpu`
- **Notes:** Updates XPU test expectations for four models, tracking Intel GPU numerical differences.

### 14. update to torch 2.15 for xpu (#50236)

- **Commit:** `7db0255f5a3790b6998344d5f064ad206a4078eb`
- **Author / Date:** Wang, Yi (2026-11-02)
- **File:** `docker/transformers-pytorch-xpu/Dockerfile`
- **Backend:** `xpu`
- **Notes:** Updates the Intel XPU CI to torch 2.15, the version carrying the XPU/SYCL kernels.

### 15. Fix Intel CPU Dockerfile: pin kernels via transformers[kernels] and drop KMP_AFFINITY (#50295)

- **Commit:** `4d9ef623e3b0a1fb6c12891a907e0e50d41f0af8`
- **Author / Date:** jiqing-feng (2026-11-20)
- **File:** `docker/transformers-intel-cpu/Dockerfile`
- **Backend:** `cpu`
- **Notes:** Fixes the Intel CPU Dockerfile by pinning kernels via transformers[kernels] and dropping KMP_AFFINITY (OpenMP affinity) for CPU inference.

### 16. OpenVINO exporter: let OpenVINO fuse attention, RoPE, the KV cache and compressed matmuls (#50311)

- **Commit:** `72b487d158496eb0b67977aa1ce93a67e685c777`
- **Author / Date:** Ilyas Moutawwakil (2026-11-06)
- **File:** `src/transformers/exporters/exporter_openvino.py`
- **Backend:** `openvino`
- **Notes:** OpenVINO exporter: lets OpenVINO fuse attention, RoPE, the KV cache and compressed matmuls, moving kernel fusion into the Intel CPU/NPU runtime.

### 17. Exporters: ONNX, OpenVINO and ExecuTorch programs load without trust_remote_code (#50886)

- **Commit:** `4738c5d7954784769db42fa76529007cfafef313`
- **Author / Date:** Ilyas Moutawwakil (2026-11-17)
- **File:** `src/transformers/exporters/exporter_executorch.py`
- **Backend:** `onnx`
- **Notes:** Exporters: ONNX, OpenVINO and ExecuTorch programs now load without trust_remote_code, enabling those non-CUDA runtimes to be used directly.

### 18. [Trainer] Compile with static shapes when the backend is neuron (#49617)

- **Commit:** `26754696fdbcdc356f07bf9762fc364923a9b71f`
- **Author / Date:** Quentin Gallouédec (2026-11-02)
- **File:** `src/transformers/trainer.py`
- **Backend:** `neuron`
- **Notes:** Trainer: compiles with static shapes when the backend is neuron (AWS Trainium), required by the Neuron XLA compiler.

### 19. [distributed - TPU] Fix tied-weight comparisons on TPUs when using TP (#50406)

- **Commit:** `92b21f8daa4b226821ab9aa5774f4b4887af0225`
- **Author / Date:** Alvaro Moran (2026-11-06)
- **File:** `src/transformers/distributed/sharding_utils.py`
- **Backend:** `tpu`
- **Notes:** Distributed TPU bugfix: fixes tied-weight comparisons on TPUs when using tensor parallelism.

### 20. Fix flaky DeepseekV32 / Whisper / HiggsAudioV2 CUDA graph capture failures (GC inside the capture, torch 2.15) (#50899)

- **Commit:** `dd623c8cf785bec63a9b1a396b846b5d121f2ace`
- **Author / Date:** Yih-Dar (2026-11-20)
- **File:** `tests/models/deepseek_v32/test_modeling_deepseek_v32.py`
- **Backend:** `cuda`
- **Notes:** Bugfix: fixes flaky DeepseekV32/Whisper/HiggsAudioV2 CUDA-graph capture failures caused by Python GC running inside the capture window.

### 21. Fix XVector outputs of the wav2vec2 family when the TDNN layers are offloaded (#50646)

- **Commit:** `fde3a3519c8d789e44f0d27082019b54463c528c`
- **Author / Date:** Yih-Dar (2026-11-12)
- **File:** `src/transformers/models/data2vec/modeling_data2vec_audio.py`
- **Backend:** `cuda`
- **Notes:** Bugfix: fixes XVector outputs of the wav2vec2 family when TDNN layers are offloaded to host memory (module offload/device_map correctness).

### 22. Bump kernels-community/flash-attn2 to v4 (#50009)

- **Commit:** `6a74bb9094493a513037f0c9812d5a97d76f4f5e`
- **Author / Date:** jiqing-feng (2026-10-27)
- **File:** `src/transformers/integrations/hub_kernels.py`
- **Backend:** `cuda`
- **Notes:** Bumps kernels-community/flash-attn2 to v4, updating the prebuilt attention kernel wheel used for the flash_attention_2 integration.

### 23. Fix check for XPU. PyTorch >= 2.6 no longer needs ipex. (#36593)

- **Commit:** `94ae1ba5b55e79ba766582de8a199d8ccf24a021`
- **Author / Date:** Kevron Rees (2025-03-07)
- **File:** `src/transformers/utils/import_utils.py`
- **Backend:** `ipex`
- **Notes:** Bugfix: corrects the XPU availability check — PyTorch >= 2.6 no longer needs IPEX, so the old requirement blocked the XPU path.

### 24. remove ipex and ccl for xpu and cpu (#42852)

- **Commit:** `683c3e9f3e0c0654497e35a2b034b011b532132e`
- **Author / Date:** Yao Matrix (2026-02-03)
- **File:** `src/transformers/trainer.py`
- **Backend:** `ipex`
- **Notes:** Removes the IPEX and CCL requirements for XPU and CPU now that upstream PyTorch covers the functionality.

### 25. Remove IPEX requirement for bitsandbytes on CPU (#38594)

- **Commit:** `e2bdc13375031735667edd3462788271ac2f32ce`
- **Author / Date:** Matthew Douglas (2025-06-11)
- **File:** `src/transformers/integrations/bitsandbytes.py`
- **Backend:** `ipex`
- **Notes:** Removes the IPEX requirement for bitsandbytes on CPU, dropping an Intel-only dependency from the quantization path.

### 26. fix xpu failures on PT 2.7 and 2.8 w/o IPEX and enable hqq cases on XPU (#39187)

- **Commit:** `b2816da8021b4e7568cb1e840a5d9aa1357c26a7`
- **Author / Date:** Yao Matrix (2025-07-08)
- **File:** `src/transformers/quantizers/quantizer_hqq.py`
- **Backend:** `ipex`
- **Notes:** Bugfix: fixes XPU failures on PyTorch 2.7/2.8 without IPEX and enables HQQ cases on XPU.

