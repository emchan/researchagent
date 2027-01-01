# Repositories cited (commit + license + access date) [#](#repositories-cited-commit--license--access-date)
All commits are `git -C <repo> rev-parse HEAD` as of 2026-12-08/09; accessed date 2026-12-08/09 for every row.

<div class="tablewrap">
| Repo | HEAD commit | HEAD date | License (file) | Backend(s) represented here |
|---|---|---|---|---|
| llama-cpp | 713fee7fb05ceb2d5850dece2233019254da2055 | 2026-12-01 | MIT (LICENSE) | CUDA, HIP (build-time hipify), SYCL, Vulkan, OpenCL, Metal, WebGPU, CPU/AMX, CANN/ACLNN, MUSA (wrapper), Hexagon/Ethos-U/zDNN (vendor wrappers), RPC |
| pytorch | 80de7d1100e5d566c62be25bc8ccaf92ca9a32f4 | 2026-11-30 | BSD-style (LICENSE) | CUDA, ROCm/HIP (CK), XPU, CPU |
| vllm | 811325430da023b4b18761a04c99ad9f9353db7f | 2026-12-01 | Apache-2.0 (LICENSE) | CUDA, ROCm/HIP, Triton, CPU |
| sglang | be59d5659e8fbdea5bca75b4235db90dd409cf30 | 2026-12-01 | Apache-2.0 (LICENSE) | CUDA, ROCm (HIP/AITER), Triton |
| flash-attention | 373c36b34670919c3b0a2bcfe1e866aca4b7a4b7 | 2026-11-30 | BSD-3-Clause (LICENSE) | CUDA (FA2 sm80, FA3 sm90, FA4 CuTe-DSL) |
| cutlass | 3e81d0d41f8741918e7e4f83f37d219d0f3ea6dc | 2026-12-01 | BSD-3-Clause (LICENSE.txt) | CUDA |
| deep-gemm | 09e7d8e7edfb12b84042526bff814844b2c1dbbf | 2026-11-26 | MIT (LICENSE) | CUDA (sm100 tcgen05) |
| deep-ep | 091d508330867de3e77c00c2c1afda14bb6e1219 | 2026-11-27 | MIT (LICENSE) | CUDA (collectives/EP) |
| nccl | 351f33fd087e0c4d0cfb99f1c61dc13da7996c28 | 2026-11-23 | Apache-2.0 w/ NVIDIA terms (LICENSE.txt) | CUDA (collectives) |
| rccl | 57e58688f44c77076ad536ef1f6b68741fc6e694 | 2026-01-22 | MIT (Modifications, LICENSE.txt) | ROCm (collectives) |
| msccl | ed4d30a87e955bdf76116242574908eb85dad32a | 2026-08-24 | MIT + NVIDIA contributions (LICENSE.txt) | CUDA (collectives) |
| deepspeed | c5423193a52109a8d12dd506f37a140688d19679 | 2026-11-29 | Apache-2.0 (LICENSE) | CUDA, CPU (optimizer) |
| triton | a75aa4e54e4ba122de828ebc17aadcdc09dfd6c5 | 2026-12-01 | MIT (LICENSE) | Triton (portable GPU DSL) |
| sycl-tla | 6274f15daf19370d50ee803cf9676f88ef05151f | 2026-11-30 | BSD-3-Clause (LICENSE.txt) | SYCL (Intel Xe/BMG) |
| sycl-compiler | aee9e285a9a04dcd4f8260fd80142a64e5fb1247 | 2026-11-30 | Apache-2.0 w/ LLVM exceptions (LICENSE.TXT) | SYCL (compiler — no tensor kernels; noted) |
| jax | 64c594abe8fb850dbfe9349607585cc3fd0141fc | 2026-11-30 | Apache-2.0 (LICENSE) | TPU (Pallas), GPU (Pallas) |
| transformers | 6e8080971c92aad57e61a62c4e684f7d7d3ab27f | 2026-11-30 | Apache-2.0 (LICENSE) | Python-level only (no raw tensor kernels in clone; noted) |
| tgi | b4adbf2f6e2e721280bd0ea5f91d70f7d033f5ed | 2026-03-21 | Apache-2.0 (LICENSE) | Python-level (Gaudi backend; noted) |
| diffusers | 04b62f96b5654d5410ffd243da81e6ea3965b757 | 2026-12-01 | Apache-2.0 (LICENSE) | Python-level (no raw tensor kernels in clone; noted) |
| mindspore | 16873579685a1662f10ebd1df068bf512f211869 | 2026-10-28 | Apache-2.0 (LICENSE) | Graph-kernel fusion planner (host-side; noted) |
| mlc-llm | ca6274826acda36fc87c9f40218a8819318ff6bb | 2026-11-21 | Apache-2.0 (LICENSE) | TVM-dependent (no raw .cu in clone; noted) |
| mlx | 85e9a4ea9b9d9b2fe6f5d0a382f86671d30dea69 | 2026-12-06 | MIT (LICENSE) | Metal (Apple) |
| openvino | 06bc815e5a4d6b17abe436b2539b84ccc5ec3595 | 2026-12-07 | Apache-2.0 (LICENSE) | CPU (JIT/snippets emitter; oneDNN delegation noted) |
| directml | 8700779fe7a09ea7a007cf3d7ab4293c78e41017 | 2026-04-27 | MIT (LICENSE) | DirectX 12 (vendor metacommands; no kernel source in clone; noted) |
| tvm | 5c101a6c40b9c6e57b675eb38e14b53fbbd2db88 | 2026-12-07 | Apache-2.0 (LICENSE) | CUDA (CUTLASS wrappers), runtime |
| thunderkittens | 67845f5fa48d05343dbbc1ba1403f11061f08d2d | 2026-09-12 | MIT (LICENSE) | CUDA (tile DSL) |
| megakernels | 7309cec801537b61fea3b50d7dfe454a6cde578e | 2025-06-02 | MIT (LICENSE) | CUDA (persistent megakernels) |
| cuda-tile | 25732e3308abd43c0aa9007a7b3b012598bbcf15 | 2026-11-06 | Apache-2.0 w/ LLVM exceptions (LICENSE.txt) | CUDA Tile IR (MLIR dialect/compiler; no handwritten kernels; noted) |
| ascend-pytorch | 4e0f0de25b51cf67a29feeb80d18918a7088440b | 2026-12-07 | Apache-2.0-style (LICENSE) | NPU/Ascend (ACLNN/ATB vendor primitives; noted) |
| xformers | bad12945ea525f3f93cfac6cc3c043cceaaf1470 | 2026-11-26 | BSD-style (LICENSE) | CUDA/Triton |
| sageattention | cd00653e84f8ad2e456c71d8ce1a915b13a960f3 | 2026-11-30 | Apache-2.0 (LICENSE) | CUDA (INT8/FP8 QK attention) |
| tensorrt-llm | 1cebe64b248006ae552b5647afd28d935dcc17ca | 2026-12-07 | NVIDIA license mix (LICENSE) | CUDA (XQA cubins, FMHA v2 host wrappers; noted) |
| tensorflow | 9ba2fdcec7c9962ef4937b6ff5ecd360ffa13ecf | 2026-11-30 | Apache-2.0 (LICENSE) | TFLite CL/OpenCL kernels catalogued in kernels.md; not excerpted here (not-checked) |
| Megatron-LM | 7f4f86c2d878cd7abb72f9de4350a07b039af803 | 2026-12-05 | NVIDIA (per-file; LICENSE) | Python-level fusions (noted) |
| linux | 292ac9b693fa0ccb541abb54c60a8507507ce364 | 2026-12-06 | GPL-2.0 (COPYING) | Accelerator driver (drivers/accel/; cross-ref drivers.md) |
</div>
**Tag legend.** `verified` = read in source at the named commit. `abridged` = excerpt shortened (boundaries marked). `not-checked` = family/backend combination not examined in this pass. `no-snippet-found` = searched, nothing source-present in the clones. `inferred` = conclusion drawn from source structure, not from a comment. `reported` = upstream comment/doc claim, not independently verified. `unverified` = seen but not cross-checked.
