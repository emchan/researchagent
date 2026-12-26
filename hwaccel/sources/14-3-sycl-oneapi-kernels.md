# 3. SYCL / oneAPI kernels [#](#3-sycl--oneapi-kernels)
- **SYCL-TLA** — Xe arch layer `include/cute/arch/copy_xe_2d.hpp`, named barriers, SPIR-V
scopes, plus example kernels: `00_bmg_gemm`, `01_bmg_gemm_with_collective_builder`, `02_bmg_gemm_mixed_dtype`, `03_bmg_gemm_streamk`, `04_bmg_grouped_gemm`, `05_bmg_gemm_with_epilogues`, `06_bmg_flash_attention`, `07_bmg_dual_gemm`, `08_bmg_gemm_f8`, `09_bmg_grouped_gemm_f8`, `10_bmg_grouped_gemm_mixed_dtype`, `11_xe20_cutlass_library`, `12_xe20_moe_gemm_cute_interface`, `13_bmg_gemm_bias`, `50_xe35_block_scaled_gemm`, `51_xe35_block_scaled_grouped_gemm` (`examples/{cute,generics,nv_sycl,python,common}`).

- **llama.cpp** — `ggml/src/ggml-sycl/` (179): `mmq.cpp`, `mmvq.cpp`, `dmmv.cpp`,
`gemm.hpp`, `fused-gemm.cpp`, `fused-gemm-esimd.cpp`, `esimd.hpp`, `fattn.cpp`, `fattn-tile.cpp`, `fattn-dpas.cpp`, `fattn-mkl.cpp`, `fattn-onednn.cpp`, `fattn-sparse.cpp`, `fattn-vec.hpp`, `norm.cpp`, `softmax.cpp`, `rope.cpp`, `binbcast.cpp`, `element_wise.cpp`, `conv.cpp`, `conv2d.cpp`, `conv2d-dw.cpp`, `conv2d-transpose.cpp`, `conv3d.cpp`, `pool.cpp`, `topk-radix.cpp`, `topk-moe.cpp`, `cumsum.cpp`, `getrows.cpp`, `set_rows.cpp`, `outprod.cpp`, `add-id.cpp`, `concat.cpp`, `cpy.cpp`, `convert.cpp`, `count-equal.cpp`, `cross_entropy_loss.cpp`, `dsv4-hc.cpp`, `gated_delta_net.cpp`, `wkv.cpp`, `gla.cpp`, `fusion.cpp`, `fwht.cpp`, `lightning-indexer.cpp`, `im2col.cpp`, `col2im-1d.cpp`, `opt-step.cpp`, `quantize.cpp`, `pad.cpp`, `pad_reflect_1d.cpp`, `repeat_back.cpp`, `set.cpp`, `argsort.cpp`, `dequantize.hpp`, `mem.cpp`, `memtrace.cpp`, `backend.hpp`, `dpct/` (CUDA-compat layer).

- **PyTorch XPU** — op implementations live in the pinned external repo
(`third_party/xpu.txt` → commit `67fe92aaf457507cddb6dcdd6d08ff182da4ad83`, i.e. `torch-xpu-ops`); in-tree dispatch in `aten/src/ATen/native/xpu/`. Findings: oneDNN SDPA training (`10ae82bf67b`), oneDNN grouped_mm (`77b184a94e5`, `4d7385b5650`), XPU `pin_memory` (`5d781579b3d`), pinned `from_blob` fix (`78e5a04f4e8`).

- **SGLang Intel** — `python/sglang/srt/layers/amx_utils.py`,
`python/sglang/srt/layers/attention/intel_amx_backend.py`, `python/sglang/srt/layers/quantization/w8a8_int8.py` XPU paths, `vllm-xpu-kernels` wheel for vLLM; `xpu_backend.py` attention.

- **SYCL compiler/runtime** — `sycl-compiler/sycl/` (device runtime, USM, graphs),
`sycl-compiler/unified-runtime/` (UR loader + adapters incl. Level Zero), `sycl-compiler/mlir/` (AMX/Joint-Matrix lowering), `sycl-compiler/llvm-spirv/`, `libsycl`, `sycl-jit`. Findings: USM address-range handle (`9cb6520984`), USM handler counterparts (`7ef4d465d8`), async-alloc fast paths (`95ed219971`, `763da34694`, `16fff99e15`), graph record/replay (`51b7323ddc`, `74eda9c0f2`), PDL spec (`862a847e07`), FP8/FP4 Joint Matrix on CRI (`93d48619f1`).

- **vLLM XPU** — `vllm/platforms/xpu.py`, `vllm/_xpu_ops.py`, `requirements/xpu.txt`
(`triton==3.9.0+xpu`, `vllm-xpu-kernels`). vLLM first built its Intel path on **IPEX** (IPEX-optimized Punica LoRA wrapper `ec261b0291`, custom MoE routing in IPEX `6e97eccf5d`, AWQ skipped-layer fix `f37e8938d2`, torch+IPEX 2.9 bump `b8328b49fb`) and then **deprecated IPEX in favour of `vllm-xpu-kernels`** (`e10604480b`, cleanup `cb9574eb85`).

- **IPEX (Intel Extension for PyTorch) as a kernel supplier** — the same migration recurs across
the ecosystem: TGI used IPEX for MoE (`a5ecd6e5` Mixtral/Phi-MoE), flash LLM/VLM (`459fbdeb`), FP8 KV-cache / softcap / sliding-window (`51a0b9d1`) and CPU/XPU stack bumps (`feaa2477`, `892a26e5`), with Triton as the fallback where IPEX had no GPTQ path (`6624fec1`); Transformers/Diffusers dropped IPEX once PyTorch ≥ 2.6 covered it (`94ae1ba5b5`, `683c3e9f3e`, `e2bdc13375`, `b2816da802`), DeepSpeed likewise (`d8e15da43`), and PyTorch exported symbols so IPEX could build on Windows (`3112d2a2b68`) before removing the in-tree IPEX Dynamo backend (`d62a80adc34`). **Net effect: IPEX kernels were replaced by upstream PyTorch XPU/SYCL, Triton, and vendor kernel packages.**

- **TensorFlow oneAPI** — `tensorflow/third_party/xla/third_party/oneccl/`,
`xla/backends/gpu/collectives/oneccl_communicator.h`, Intel Triton hook under `third_party/xla/third_party/triton/intel_xpu/` (`491cd4a15dd`, `281d38c5ecd`, `9effe926488`).

<hr>
