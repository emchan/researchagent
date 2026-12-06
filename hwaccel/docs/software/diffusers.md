# Findings — diffusers

Generated from [`findings.db`](../../findings.db) — 21 findings across 7 backends. See also [`findings.md`](../findings.md) (all projects) and [`findings.html`](../findings.html) (interactive).

## Summary table

| Backend | Findings | Latest commit (date) | Example |
|---|---:|---|---|
| `cuda` | 6 | `644aa884c4e4` (2026-11-27) | [hooks] support generic wrapper subclass tensors in group offloading (#15383) |
| `xpu` | 4 | `1e004eb6ec94` (2026-10-12) | xpu supports TP as well (#15013) |
| `rocm` | 3 | `a4f3082873d1` (2026-11-17) | [ROCm] Copy strided K/V before native SDPA on gfx1100 when they exceed the cache (#15291) |
| `neuron` | 3 | `40e551a4380c` (2026-10-28) | [docs] AWS Trainium: rewrite guide for native TorchNeuron support (#15138) |
| `metal` | 3 | `e97a1ad2a287` (2026-06-23) | Enable BitsAndBytes quantization in MPS (#13915) |
| `tpu` | 1 | `1d5d056ecff3` (2026-10-09) | [TPU] TorchTPU backend integration - eager / torch.compile / tp (#14039) |
| `npu` | 1 | `cc8644b447d8` (2026-09-21) | Fix Ascend NPU RMSNorm and fused-attention mask shapes (#14288) |
| **all** | **21** | | |

## Findings

### 1. [ROCm] Copy strided K/V before native SDPA on gfx1100 when they exceed the cache (#15291)

- **Commit:** `a4f3082873d199e352b37329f48ecfd6c4cbf869`
- **Author / Date:** Sylvan Liu (2026-11-17)
- **File:** `src/diffusers/models/attention_dispatch.py`
- **Backend:** `rocm`
- **Notes:** ROCm: copies strided K/V tensors before native SDPA on gfx1100 when they exceed the L2 cache, fixing an AMD attention performance/correctness issue.

### 2. Add `aiter_sage_hub` attention backend for AMD RDNA4 (gfx1201) (#15060)

- **Commit:** `a05aefa8b970765a8366b70537edc6e3a9cb2c93`
- **Author / Date:** Sylvan Liu (2026-10-29)
- **File:** `src/diffusers/models/attention_dispatch.py`
- **Backend:** `rocm`
- **Notes:** Adds the aiter_sage_hub attention backend for AMD RDNA4 (gfx1201), routing SAGE quantized attention through AITER on Radeon.

### 3. [FA2] Use `kernels-community/aiter-flash-attn-ck` Hub kernel for ROCm FlashAttention (drop `aiter` dependency) (#14436)

- **Commit:** `8222302f0340744fdc71e85362d76f7b8ccd8ae6`
- **Author / Date:** BADAOUI Abdennacer (2026-08-14)
- **File:** `src/diffusers/utils/__init__.py`
- **Backend:** `rocm`
- **Notes:** ROCm: uses the kernels-community/aiter-flash-attn-ck Hub kernel for FlashAttention on AMD, dropping the direct aiter build dependency.

### 4. [docs] AWS Trainium: rewrite guide for native TorchNeuron support (#15138)

- **Commit:** `40e551a4380c0a48333f3eeb032ed7da1f361297`
- **Author / Date:** Jingya HUANG (2026-10-28)
- **File:** `docs/source/en/_toctree.yml`
- **Backend:** `neuron`
- **Notes:** Docs: rewrites the AWS Trainium guide for native TorchNeuron support instead of Optimum-Neuron.

### 5. refactor: drop the Neuron RoPE path in Qwen Image (#15042)

- **Commit:** `4113984327a4c96c57df4eceb6ccb02fafb527d3`
- **Author / Date:** Jingya HUANG (2026-10-15)
- **File:** `src/diffusers/models/transformers/transformer_qwenimage.py`
- **Backend:** `neuron`
- **Notes:** Refactor: drops the Neuron-specific RoPE path in Qwen Image now that native Neuron handles it.

### 6. [core] Support tensor parallelism for model inference (CUDA, Neuron) (#13718)

- **Commit:** `7d2e86a85a372df75ee2ccefe84e5a44cfc60429`
- **Author / Date:** Jingya HUANG (2026-08-19)
- **File:** `src/diffusers/hooks/tensor_parallel_neuron.py`
- **Backend:** `neuron`
- **Notes:** Core: supports tensor parallelism for model inference on CUDA and Neuron, adding Trainium to the TP backends.

### 7. [TPU] TorchTPU backend integration - eager / torch.compile / tp (#14039)

- **Commit:** `1d5d056ecff3a8c1d887a7dd1aa66ca4a0323458`
- **Author / Date:** Jingya HUANG (2026-10-09)
- **File:** `src/diffusers/utils/__init__.py`
- **Backend:** `tpu`
- **Notes:** TPU: adds the TorchTPU backend integration covering eager, torch.compile and tensor parallel execution.

### 8. xpu supports TP as well (#15013)

- **Commit:** `1e004eb6ec9435349c4a6dd6d1c44c7e0fec6b40`
- **Author / Date:** Wang, Yi (2026-10-12)
- **File:** `src/diffusers/hooks/tensor_parallel.py`
- **Backend:** `xpu`
- **Notes:** XPU: tensor parallelism now works on Intel GPUs.

### 9. Fix AuraFlow model parallelism device mismatch and update XPU IP-Adap… (#14273)

- **Commit:** `bb56997d4b7e87f0743f26a612f49ec4e7ce7213`
- **Author / Date:** Wang, Yi (2026-08-13)
- **File:** `src/diffusers/models/transformers/auraflow_transformer_2d.py`
- **Backend:** `xpu`
- **Notes:** Bugfix: fixes an AuraFlow model-parallelism device mismatch and updates XPU IP-Adapter expectations.

### 10. Enable TorchAO int4wo quantization tests on XPU (#13537)

- **Commit:** `8ee10d8536df5dc077e6fa229d3658e47788a75b`
- **Author / Date:** jiqing-feng (2026-05-06)
- **File:** `tests/models/testing_utils/quantization.py`
- **Backend:** `xpu`
- **Notes:** Enables TorchAO int4 weight-only quantization tests on XPU, validating the Intel GPU quantized path.

### 11. Loose the criteria tolerance appropriately for Intel XPU devices (#12460)

- **Commit:** `7536f647e4144c7acaf9e140893ff7edb85bf9a3`
- **Author / Date:** kaixuanliu (2025-10-24)
- **File:** `tests/pipelines/kandinsky2_2/test_kandinsky_controlnet.py`
- **Backend:** `xpu`
- **Notes:** Relaxes test criteria for Intel XPU devices, tracking SYCL numerical differences.

### 12. Enable BitsAndBytes quantization in MPS (#13915)

- **Commit:** `e97a1ad2a287c1e8c0f54d63cdccdb0fdf810e1b`
- **Author / Date:** Lucas Ste (2026-06-23)
- **File:** `src/diffusers/quantizers/bitsandbytes/bnb_quantizer.py`
- **Backend:** `metal`
- **Notes:** Enables BitsAndBytes quantization on MPS (Apple GPU), allowing 4-bit inference on Apple Silicon.

### 13. Rope in float32 for mps or npu compatibility (#12665)

- **Commit:** `01a56927f1603f1e89d1e5ada74d2aa75da2d46b`
- **Author / Date:** David Bertoin (2025-11-15)
- **File:** `src/diffusers/models/transformers/transformer_prx.py`
- **Backend:** `metal`
- **Notes:** Computes RoPE in float32 for MPS/NPU compatibility, fixing devices without bf16 RoPE support.

### 14. Fix MPS compatibility in get_1d_sincos_pos_embed_from_grid #12432 (#12449)

- **Commit:** `74b5fed43484135cd80496ab7b3ffc7936fb1ac5`
- **Author / Date:** Aishwarya Badlani (2025-10-23)
- **File:** `src/diffusers/models/embeddings.py`
- **Backend:** `metal`
- **Notes:** Bugfix: fixes MPS compatibility in get_1d_sincos_pos_embed_from_grid on Apple GPUs.

### 15. Fix Ascend NPU RMSNorm and fused-attention mask shapes (#14288)

- **Commit:** `cc8644b447d8f11074d3df06d0ee0e3e7c91bf75`
- **Author / Date:** TMC (2026-09-21)
- **File:** `src/diffusers/models/attention_dispatch.py`
- **Backend:** `npu`
- **Notes:** Bugfix: fixes Ascend NPU RMSNorm and fused-attention mask shapes.

### 16. Synchronize the compute stream before offloading to disk (#14657)

- **Commit:** `a3e0b8ec235c27a6c17a21976daf7fd32d819d05`
- **Author / Date:** jiqing-feng (2026-09-18)
- **File:** `src/diffusers/hooks/group_offloading.py`
- **Backend:** `cuda`
- **Notes:** Synchronizes the compute stream before offloading weights to disk, fixing a race in the model offload path (host<->device staging).

### 17. support group offloading under auto offloading (#14358)

- **Commit:** `cae82a76925be058790096068ea43dcc28075f02`
- **Author / Date:** YiYi Xu (2026-08-02)
- **File:** `src/diffusers/modular_pipelines/components_manager.py`
- **Backend:** `cuda`
- **Notes:** Supports group offloading under auto offloading, letting module groups be staged to CPU/NVMe memory automatically.

### 18. [hooks] support generic wrapper subclass tensors in group offloading (#15383)

- **Commit:** `644aa884c4e46c37c6998252ca7c96be939cc292`
- **Author / Date:** Dhruv Nair (2026-11-27)
- **File:** `src/diffusers/hooks/group_offloading.py`
- **Backend:** `cuda`
- **Notes:** Hooks: supports generic wrapper subclass tensors in group offloading, so offloaded weights survive tensor wrappers.

### 19. Fix flash/sage varlen prep under torch.compile with dynamic shapes (#14568)

- **Commit:** `80c7ed262aeffbeb43ef13ae04baeb9b84515a69`
- **Author / Date:** Shivam Shrirao (2026-09-20)
- **File:** `src/diffusers/models/attention_dispatch.py`
- **Backend:** `cuda`
- **Notes:** Bugfix: fixes flash/sage varlen preparation under torch.compile with dynamic shapes, avoiding recompiles/graph breaks.

### 20. fix: prefer latest flash attn2 (#15000)

- **Commit:** `74fb49b5506a6960d55de0f7e6f4e0631213dc63`
- **Author / Date:** drbh (2026-11-10)
- **File:** `src/diffusers/models/attention_dispatch.py`
- **Backend:** `cuda`
- **Notes:** Prefers the latest flash-attn 2 build when resolving the attention kernel.

### 21. Fix PriorTransformer Group Offloading Bug (#14695)

- **Commit:** `937bf6e046def4b1364728ba739e70c5b4b01ff0`
- **Author / Date:** dg845 (2026-09-03)
- **File:** `src/diffusers/models/transformers/prior_transformer.py`
- **Backend:** `cuda`
- **Notes:** Bugfix: fixes the PriorTransformer group-offloading bug where offloaded modules were never moved back to the device.

