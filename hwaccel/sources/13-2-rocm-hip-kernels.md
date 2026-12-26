# 2. ROCm / HIP kernels [#](#2-rocm--hip-kernels)
- **PyTorch** — ROCm builds hipify the CUDA kernels, plus AMD-only sources in
`aten/src/ATen/native/hip/` (`bgemm_kernels`, `ck_bgemm.h`, `ck_bgemm_bfloat16.hip`, `ck_gemm.h`, `ck_gemm_bfloat16.hip`, …) driven by `USE_ROCM_CK_GEMM`, `USE_ROCM_CK_SDPA`, `USE_ROCM_CK_SDPA_GFX11`, `USE_ROCM_CK_SDPA_GFX12`; the CK and AITER kernel bodies are pulled in as `third_party/composable_kernel` / `third_party/aiter` submodules (declared in `third_party/.gitmodules`, not fetched in this clone). Findings: allocator fd-form runtime choice (`f2a2d5338c8`, `205e1e1fca6`), graph node priority on ROCm 10.2+ (`747a7b004a0`), gfx942 CK FMHA instances (`6936fc21ec2`), gfx950/gfx1250 cumsum/cumprod (`1da6336ad21`), FlyDSL TopK (`06727185f91`), MoRI EP backend (`fd770cc55b3`), group-GEMM heuristic (`be6edbd6b5c`).

- **llama.cpp** — `ggml/src/ggml-hip/` contains **only `CMakeLists.txt`**: the HIP backend
compiles the same 309 CUDA kernel sources with hipcc/clang (MMQ→MFMA/WMMA). GCN-specific sparse flash-attention was added inside `ggml-cuda/` (`bb5aacd61`). Switches: `GGML_HIP`, `GGML_HIP_GRAPHS`, `GGML_HIP_RCCL`, `GGML_HIP_NO_VMM`, `GGML_HIP_MMQ_MFMA`, `GGML_HIP_EXPORT_METRICS`.

- **vLLM** — `csrc/rocm/`: `attention_dispatch.cu`, `q_gemm_rdna3.cu`, `q_gemm_rdna3_wmma.cu`,
`moe_q_gemm_rdna3.cu`, `moe_w4a8_decode_rdna3.cu`, `mxfp4_w4a8_gemv_rdna3.cu`, `qdq_4_rdna3.cuh`, `rdna_prefill_attn.cu`, `rdna_decode_attn.cu`, `rdna_registry.cu`, `rdna_attn_{common,instances,launch,types}`, `rdna{35}_gdn_chunked.cu`, `skinny_gemms*` (int4 N1–N8, split-K), `quickreduce/`; AITER bindings in `vllm/_aiter_ops.py`, `vllm/kernels/aiter_ops.py`, platform in `vllm/platforms/rocm.py` + `rocm_device_memory.py`.

- **SGLang** — `python/sglang/srt/layers/attention/`: `aiter_backend.py`,
`aiter_mla_gluon.py`, `aiter_triton_mla.py`, `aiter_utils.py`, `hip_flash_mla.py`, `triton_backend_hip.py`, `triton_draft_hip.py`, `deepseek_v4_backend_hip_radix.py`, `attn_residual_hip.py`.

- **Triton** — `third_party/amd/` (compiler, `driver.c`/`driver.py`, `include/`, `lib/`):
CDNA4/CDNA5 & gfx1250 TDM copies, LDS/partition layouts, WMMA, `libdevice.ffs` (`24667335dc`, `edb9e623fb`, `d98b6b2a93`, `ecd97a63d1`).

- **RCCL** — `src/device/`: `common.cu`, `onerank.cu`, `all_reduce.h`, `all_gather.h`,
`reduce.h`/`reduce_kernel.h`, `reduce_scatter.h`, `broadcast.h`, `sendrecv.h`, `prims_ll.h`/`prims_ll128.h`/`prims_simple.h`, `op128.h`, `symmetric/`, plus AMD-only `alltoall_gda.h`, `alltoall_pivot.h`, `msccl_kernel_impl.h`, `rccl_metadata.h`, `rccl_ptr.h`; host side `src/transport/`, `src/msccl.cc`, `src/rccl_wrap.cc`, `src/enhcompat.cc`.

- **FlashAttention / xFormers** — `flash-attention/setup.py` exposes `BUILD_TARGET=rocm` with
`ROCM_BACKEND ∈ {triton, ck}` and `FLASH_ATTENTION_USE_SYSTEM_AITER` (`9c6d9297`); xFormers keeps AMD attention kernels (`9a2cd3ef`, `836cd905`, `baf5eb1f`, `08d670ad`).

- **TensorFlow** — `tensorflow/third_party/xla/xla/stream_executor/rocm/`, ROCm CI in
`tensorflow/tools/ci_build/linux/rocm/`; findings: gfx950 non-temporal cache hints (`e8cf9e2f5ed`), exportable VMM handles (`033acd43118`), device warp-size coalescing (`af20b750377`).

- **DirectML (adjacent AMD/Intel/NPU path)** — see §7.
<hr>
