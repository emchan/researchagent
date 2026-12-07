# Authors of Non-CUDA / CUDA-Backend Work

This document records the people behind the 686 findings in `findings.db`: who they are,
which projects they touched, their (inferred) affiliation, the languages each project is written
in, and what they are notable for. Commit dates span 2020-01-09 → 2026-12-07; 480 of the
686 findings concern non-CUDA backends and 206 concern CUDA features/bugs.

**Method / caveats**
- Author name, e-mail and date were read from the commits recorded in `findings.db`
  (`git show -s --format=%an|%ae|%aI <commit_id>`), so every row is tied to a real commit hash.
- **Affiliation is inferred from the commit e-mail domain.** Contributors using
  `users.noreply.github.com` or a personal domain are listed as unaffiliated unless another of
  their findings used a corporate address. Real employers may differ.
- Mirror/automation identities appear in these histories and are *not* independent people:
  `i-robot` (9), `A. Unique TensorFlower` (7), `jax authors` (4), `bottler` (1), `LightSeek Foundation` (1).
- Languages are a file census of each repository (`git ls-files` extension counts), not of the
  individual's own code.
- 422 distinct author identities contributed the 686 findings; only 8 span
  ≥2 projects, which shows backend work is organised per-vendor rather than per-person.

Regenerate with `python3 helpers/make_authors.py`.

## Affiliation rollup

| Affiliation | Findings | Distinct authors | Main projects | Main backends |
|--|--:|--:|---|---|
| GitHub (unspecified) | 127 | 93 | vllm, xformers, tvm, transformers | cuda, rocm, vulkan, tpu |
| independent/unspecified | 122 | 74 | thunderkittens, pytorch, deepspeed, sageattention | cuda, rocm, metal, cpu |
| Intel | 114 | 57 | sycl-compiler, tgi, pytorch, vllm | sycl, xpu, amx, ipex |
| AMD | 51 | 41 | rccl, sglang, pytorch, vllm | rocm, amx |
| NVIDIA | 48 | 28 | nccl, Megatron-LM, cuda-tile, cutlass | cuda, vulkan, cpu |
| Google | 29 | 19 | tensorflow, jax | triton, cpu, cuda, vulkan |
| huawei.com | 20 | 17 | ascend-pytorch, mindspore, sglang | hccl, npu |
| qti.qualcomm.com | 16 | 4 | llama-cpp | opencl, vulkan |
| Tencent | 16 | 12 | deepspeed, sageattention, sglang, deep-ep | cuda, npu, rocm, musa |
| Microsoft | 15 | 4 | msccl, directml | cuda, dml |
| Meta | 15 | 12 | pytorch, xformers, triton | cuda, rocm, cpu |
| independent (163.com) | 14 | 6 | mindspore, deepspeed, sageattention, cutlass | npu, cuda, metal, amx |
| independent | 12 | 5 | llama-cpp, tgi, sycl-tla | sycl, cuda, metal, webgpu |
| DeepSeek | 12 | 2 | deep-ep, deep-gemm | cuda |
| Hugging Face | 8 | 5 | llama-cpp, tgi, transformers | webgpu, neuron, amx, metal |
| TensorFlow (Google) | 7 | 1 | tensorflow | opencl, vulkan, metal |
| Microsoft (outlook) | 7 | 5 | sglang, deepspeed, ascend-pytorch, vllm | cuda, xpu, hccl, musa |
| Red Hat | 6 | 1 | llama-cpp | vulkan |

## Top contributors

| # | Author | Affiliation (from commit e-mail) | Projects (findings) | Backends | Findings | Active window |
|--:|---|---|---|---|--:|---|
| 1 | Wang, Yi | Intel | tgi×19, diffusers×2, transformers×1 | xpu, ipex, hpu, oneapi | 22 | 2024-10-30 → 2026-11-02 |
| 2 | Stuart Sul | independent/unspecified | thunderkittens×14 | cuda, cpu | 14 | 2025-10-09 → 2026-08-18 |
| 3 | i-robot | independent (163.com) | mindspore×9 | npu | 9 | 2024-06-27 → 2024-07-26 |
| 4 | Diego Caballero | NVIDIA | cuda-tile×8 | cuda | 8 | 2025-12-17 → 2026-11-06 |
| 5 | lhez | qti.qualcomm.com | llama-cpp×7 | opencl | 7 | 2026-11-09 → 2026-11-30 |
| 6 | A. Unique TensorFlower | TensorFlow (Google) | tensorflow×7 | opencl, vulkan, metal | 7 | 2020-01-09 → 2026-11-24 |
| 7 | Chenggang Zhao | DeepSeek | deep-gemm×4, deep-ep×3 | cuda | 7 | 2025-04-07 → 2026-10-14 |
| 8 | Saeed Maleki | Microsoft | msccl×7 | cuda | 7 | 2021-09-22 → 2023-08-21 |
| 9 | Tianqi Chen | GitHub (unspecified) | tvm×7 | vulkan, rocm, hexagon, cpu | 7 | 2026-10-12 → 2026-10-19 |
| 10 | Ruben Ortlam | Red Hat | llama-cpp×6 | vulkan | 6 | 2026-11-20 → 2026-11-30 |
| 11 | Justin Stoecker | Microsoft | directml×6 | dml | 6 | 2021-01-04 → 2024-08-21 |
| 12 | Mohit Sharma | independent/unspecified | tgi×6 | rocm | 6 | 2024-12-18 → 2025-04-07 |
| 13 | Nikita Shulga | independent/unspecified | pytorch×5 | cpu, metal | 5 | 2026-11-04 → 2026-11-27 |
| 14 | Venus-Tzz | Tencent | deepspeed×5 | npu | 5 | 2026-09-18 → 2026-11-10 |
| 15 | jiqing-feng | Intel | transformers×3, diffusers×2 | xpu, cuda, cpu | 5 | 2026-05-06 → 2026-11-20 |
| 16 | Shangyan Zhou | DeepSeek | deep-ep×5 | cuda | 5 | 2025-07-11 → 2025-09-25 |
| 17 | Artur Gainullin | Intel | sycl-compiler×4 | sycl | 4 | 2026-10-01 → 2026-11-09 |
| 18 | Jeff Bolz | NVIDIA | llama-cpp×4 | vulkan | 4 | 2026-11-19 → 2026-11-30 |
| 19 | fengqing.lu | Intel | pytorch×4 | xpu | 4 | 2026-11-05 → 2026-11-19 |
| 20 | jax authors | Google | jax×4 | tpu, triton, cuda | 4 | 2026-09-16 → 2026-11-30 |
| 21 | BADAOUI Abdennacer | GitHub (unspecified) | transformers×3, diffusers×1 | rocm | 4 | 2026-08-14 → 2026-11-26 |
| 22 | Jingya HUANG | GitHub (unspecified) | diffusers×4 | neuron, tpu | 4 | 2026-08-19 → 2026-10-28 |
| 23 | Qianfeng | AMD | xformers×4 | rocm | 4 | 2025-03-06 → 2025-07-10 |
| 24 | jason-huang03 | independent/unspecified | sageattention×4 | cuda, triton | 4 | 2024-11-11 → 2024-11-17 |
| 25 | Jordan Juravsky | Mindcharger/Nebius | megakernels×4 | cuda | 4 | 2025-05-27 → 2025-05-28 |
| 26 | shaofeiqi | qti.qualcomm.com | llama-cpp×4 | opencl | 4 | 2026-11-11 → 2026-11-22 |
| 27 | Xiaowei Ren | NVIDIA | Megatron-LM×4 | cuda | 4 | 2026-11-14 → 2026-12-02 |
| 28 | taozha2 | Intel | sycl-tla×3 | sycl | 3 | 2026-05-11 → 2026-08-10 |
| 29 | Jiexin-Zheng | Intel | sycl-tla×3 | sycl | 3 | 2026-05-13 → 2026-11-20 |
| 30 | Adam Siemieniuk | Intel | sycl-compiler×3 | amx | 3 | 2026-10-09 → 2026-10-13 |
| 31 | Pascal | independent | llama-cpp×3 | metal, webgpu, cuda | 3 | 2026-11-29 → 2026-11-30 |
| 32 | Fabio Riccardi | Google | tensorflow×3 | vulkan | 3 | 2020-03-31 → 2020-09-10 |
| 33 | Bin Bao | Meta | pytorch×3 | cuda | 3 | 2026-11-13 → 2026-11-13 |
| 34 | Frank Lin | independent/unspecified | pytorch×3 | cuda | 3 | 2026-07-07 → 2026-10-13 |
| 35 | Lei Zhang | independent/unspecified | triton×3 | rocm | 3 | 2026-09-01 → 2026-11-14 |
| 36 | Keren Zhou | OpenAI | triton×3 | cuda | 3 | 2025-10-28 → 2026-08-11 |
| 37 | Chaojun Zhang | Intel | vllm×3 | xpu, ipex | 3 | 2025-07-29 → 2026-11-30 |
| 38 | Ma, Guokai | independent/unspecified | deepspeed×3 | xpu, ipex | 3 | 2026-03-02 → 2026-11-15 |
| 39 | kaixuanliu | Intel | transformers×2, diffusers×1 | xpu | 3 | 2025-10-24 → 2026-11-27 |
| 40 | Daniël de Kok | independent | tgi×3 | cuda | 3 | 2025-01-17 → 2025-09-08 |

## Cross-project contributors

| Author | Findings | Projects | Backends | Contact domain |
|---|--:|---|---|---|
| Wang, Yi | 22 | tgi (19), diffusers (2), transformers (1) | xpu, ipex, hpu, oneapi | `intel.com` |
| Chenggang Zhao | 7 | deep-gemm (4), deep-ep (3) | cuda | `deepseek.com` |
| jiqing-feng | 5 | transformers (3), diffusers (2) | xpu, cuda, cpu | `intel.com` |
| BADAOUI Abdennacer | 4 | transformers (3), diffusers (1) | rocm | `users.noreply.github.com` |
| kaixuanliu | 3 | transformers (2), diffusers (1) | xpu | `intel.com` |
| Levon Ter-Grigoryan | 2 | tensorflow (1), jax (1) | triton, cuda | `google.com` |
| drbh | 2 | transformers (1), diffusers (1) | rocm, cuda | `gmail.com` |
| Alvaro Moran | 2 | transformers (1), tgi (1) | tpu, neuron | `users.noreply.github.com` |

## Per-project leads and languages

| Project | Findings | Lead authors (count) | Dominant affiliations | Primary languages |
|--|--:|---|---|---|
| pytorch | 52 | Nikita Shulga (5), fengqing.lu (4), Bin Bao (3) | independent/unspecified×14, Intel×14, Meta×12 | Python, C++, CUDA, C |
| llama-cpp | 51 | lhez (7), Ruben Ortlam (6), Jeff Bolz (4) | qti.qualcomm.com×16, independent/unspecified×7, Red Hat×6 | C++, TS, CUDA, OpenCL C |
| vllm | 39 | Chaojun Zhang (3), Kunshang Ji (3), big_yellow_duck (2) | Intel×14, GitHub (unspecified)×13, AMD×6 | Python, Rust, CUDA, C++ |
| sglang | 34 | Kevin Mi (2), jacky.cheng (2), Ma Mingfei (2) | GitHub (unspecified)×7, AMD×7, Intel×7 | Python, Rust, CUDA, C++ |
| tgi | 34 | Wang, Yi (19), Mohit Sharma (6), Daniël de Kok (3) | Intel×19, independent/unspecified×6, independent×5 | Python, Rust, CUDA, C++ |
| tensorflow | 30 | A. Unique TensorFlower (7), Fabio Riccardi (3), Christian Sigg (2) | Google×15, TensorFlow (Google)×7, Intel×4 | C++, Python, Starlark, Protobuf |
| sycl-compiler | 26 | Artur Gainullin (4), Adam Siemieniuk (3), Krzysztof Filipek (2) | Intel×24, nisshoko.net×1, independent/unspecified×1 | C++, C, Fortran, Python |
| deepspeed | 26 | Venus-Tzz (5), Ma, Guokai (3), Hangsong Gu (2) | independent/unspecified×10, Tencent×6, GitHub (unspecified)×4 | Python, C++, CUDA, Metal (MSL) |
| transformers | 26 | BADAOUI Abdennacer (3), jiqing-feng (3), Kashif Rasul (2) | GitHub (unspecified)×10, Intel×8, independent/unspecified×6 | Python |
| triton | 22 | Lei Zhang (3), Keren Zhou (3), PMylon (2) | independent/unspecified×7, AMD×5, OpenAI×5 | Python, C++, CUDA, C |
| jax | 22 | jax authors (4), magaonka-amd (2), Gulsum Gudukbay Akbulut (2) | Google×14, AMD×6, Intel×1 | Python, C++, Starlark, Protobuf |
| diffusers | 21 | Jingya HUANG (4), Sylvan Liu (2), Wang, Yi (2) | GitHub (unspecified)×9, Intel×5, independent/unspecified×5 | Python |
| directml | 20 | Justin Stoecker (6), Patrice Vignola (2), Christian Larson (2) | Microsoft×7, independent/unspecified×6, GitHub (unspecified)×4 | Python, C++ |
| rccl | 19 | mberenjk (2), prasanna-amd (2), Nusrat Islam (2) | AMD×11, GitHub (unspecified)×6, Pensando/AMD×2 | C++, Python, CUDA, C |
| thunderkittens | 19 | Stuart Sul (14), Dylan Lim (3), nashbrown (2) | independent/unspecified×16, Together AI×3 | CUDA, Python |
| sycl-tla | 18 | taozha2 (3), Jiexin-Zheng (3), Luo Yu (2) | Intel×13, GitHub (unspecified)×3, independent×2 | C++, JS, Python, CUDA |
| xformers | 18 | Qianfeng (4), Jeremy Reizenstein (3), danthe3rd (2) | GitHub (unspecified)×11, AMD×4, Meta×2 | Python, CUDA |
| flash-attention | 18 | Michael Melesse (3), Johnson (1), Hosang Yoon (1) | independent/unspecified×9, GitHub (unspecified)×7, AMD×1 | CUDA, Python, C++ |
| cutlass | 18 | Qi Yuhang (3), aragorn-guan (2), Sreeram Vennam (2) | GitHub (unspecified)×8, NVIDIA×6, independent/unspecified×3 | CUDA, Python, C++, JS |
| nccl | 18 | RunguoLi (3), Kamil Iskra (3), Justus Calvin (2) | NVIDIA×14, independent/unspecified×4 | C++, Python, CUDA, Rust |
| deep-ep | 18 | Shangyan Zhou (5), Chenggang Zhao (3), fzyzcjy (1) | DeepSeek×8, GitHub (unspecified)×6, Tencent×2 | CUDA, Python, C++ |
| tvm | 17 | Tianqi Chen (7), Akaash Parthasarathy (3), Bohan Hou (2) | GitHub (unspecified)×11, independent/unspecified×3, outlook.at×1 | Python, C++, Java, CUDA |
| mindspore | 17 | i-robot (9), 熊攀 (2), yuchaojie (1) | independent (163.com)×9, huawei.com×8 | C++, Python, CUDA, C |
| ascend-pytorch | 17 | Tamaru_DFM (2), ccyyccyyccyycc (2), limuan (2) | huawei.com×11, h-partners.com×3, Microsoft (outlook)×2 | Python, C++ |
| deep-gemm | 16 | Chenggang Zhao (4), Ray Wang (2), Zhean Xu (2) | GitHub (unspecified)×6, DeepSeek×4, NVIDIA×2 | CUDA, C++, Python |
| sageattention | 15 | jason-huang03 (4), Nicholas Kwan (2), hejun01 (1) | independent/unspecified×9, Tencent×3, NetEase×1 | Python, CUDA, C++ |
| mlx | 15 | Aman Chadha(IVIXMMI) (2), Daniel Hiltgen (2), Yutong Sun (1) | independent/unspecified×8, GitHub (unspecified)×6, gatech.edu×1 | C++, CUDA, Python, Metal (MSL) |
| Megatron-LM | 14 | Xiaowei Ren (4), wdykas (2), li-lizhe (1) | NVIDIA×10, GitHub (unspecified)×2, Tencent×1 | Python, C++, CUDA |
| msccl | 12 | Saeed Maleki (7), Yifan Xiong (2), Olli Saarikivi (1) | Microsoft×8, yandex.com×2, hotmail.com×1 | C++, CUDA, C, Python |
| cuda-tile | 9 | Diego Caballero (8), Brunno Goldstein (1) | NVIDIA×9 | C++, Python, C |
| megakernels | 4 | Jordan Juravsky (4) | Mindcharger/Nebius×4 | Python, CUDA |
| linux | 1 | Linus Torvalds (1) | linux-foundation.org×1 | C, Rust, Python, C++ |

## Notable individuals and what they did

- **Stuart Sul** (ThunderKittens) — owns the tile-primitive layer: SM120 support (`d60dc325`),
  ARM-CPU compatibility (`02e9acbd`), pinned host memory (`41f4c2a7`), TMA descriptor prefetch
  (`7c60e091`), cluster sync primitives (`82628bee`), NVRTC/CUDA-13 fixes (`0230013a`).
- **Keren Zhou** (Triton) — Proton profiler + CUDA-graph tracing work: multi-stream AMD graph test
  (`c57bf6d2c`), GC-during-capture fix (`758c62f22`), vLLM-compatible graph tracing for expert
  parallelism (`3c2e6f87d`).
- **Qianfeng Zhang** (AMD, xFormers) — maintains the AMD memory-efficient attention kernels
  upstreamed into xFormers (`9a2cd3ef` prefetch pipeline, `836cd905`, `baf5eb1f`, `528e5ae2`).
- **Venus-Tzz** (Ascend, DeepSpeed) — the Huawei NPU kernel line: graph ops (`478228b64`), CANN
  pinned-host registration (`0ca14e831`), FusedLion/LAMB/Quantizer (`2b14a066b`), RoPE/KV-cache
  correctness (`a7c01f574`), LAMB + int4/int8 dequant fix (`f7a717775`).
- **Mohit Sharma** (ROCm, TGI) — ported FP8 KV cache, Marlin/MoE kernels and flash-decoding to
  ROCm (`c20025db`, `e07acc7f`, `880ab9c2`, `8f66d323`, `c07a2cc8`).
- **Justin Stoecker** (Microsoft, DirectML) — DML graph compilation/device work (`61a1a5085`
  CompileGraph, `32e3d1295` serialized graphs) and quantized conv ops (`d1bb24b31`, `4d65cad0b`).
- **Wang, Yi** (Intel) — the most cross-cutting contributor: XPU/oneAPI/IPEX work across TGI
  (`6a2fa835` XCCL, `f6005d68` XPU LoRA, `6685e8fc` oneAPI image), Diffusers (`1e004eb6e`,
  `bb56997d4`) and Transformers (`7db0255f5`).
- **llama.cpp's backend spread** — Jeff Bolz (NVIDIA, Vulkan: `779b413a6` FP8/scaled matmul),
  Pascal (independent, CUDA/Metal/ROCm), cwriter (SYCL), Xuan-Son Nguyen (Hugging Face, WebGPU),
  each carrying a different backend's findings.
- **Artur Gainullin / Krzysztof Filipek** (Intel, sycl-compiler) — SYCL graph record-replay
  (`51b7323ddc`, `74eda9c0f2`); **Dounia Khaldi** (Intel) — AMX/Joint-Matrix (`93d48619f1`,
  `c3c5d6383b`); **taozha2 / Jiexin-Zheng / Luo Yu** (Intel) and **Marcin Spoczynski**
  (independent) — the sycl-tla BMG GEMM regression, Xe load fixes and FMHA LSE output.
- **Shangyan Zhou** and **Chenggang Zhao** (DeepSeek) — the expert-parallel line across DeepEP and
  DeepGEMM: cuMem cross-process sharing (`9249c25`), graph-safe dispatch (`92fe2de`, `a8299ca`),
  Mega-MoE/FP4 indexer (`7f2a703`), replay-safe split barriers (`5081f85`).
- **Diego Caballero** (NVIDIA, cuda-tile) — owns the CUDA Tile IR release/LLVM-sync cadence.
- **Nikita Shulga** (PyTorch) — Metal SDPA exposure (`83e3e8add0d`), AArch64 oneDNN default
  (`c38c89461d5`), macOS wheel/oneDNN build changes (`d5e5e58e1ef`, `1868c33e439`).
- **Bin Bao** (Meta, PyTorch) — the AOTInductor CUDA-graph runtime (`84d2ed18688`, `53b8994d96a`,
  `e361c411356`).
- **Saeed Maleki** (Microsoft, MSCCL) — the custom-collective runtime: LL/LL128 and 2-D
  hierarchical AllToAll (`e74fa51`, `10d847e`), runtime algorithm selection (`0e490fc`),
  scratch-pad preallocation (`84856d9`) and the half-precision/clipping fixes (`baa3a6e`,
  `b8d148f`); Yifan Xiong added the 2-D AllToAll and CUDA 11.6 device-link fix (`80ce192`).
- **Jordan Juravsky / Benjamin Spector** (Mindcharger-Nebius / Stanford) — the
  persistent-megakernel line built on ThunderKittens (`f1983a8`, `d94e12c`).

## Reading the affiliation signal

- **Intel** dominates the SYCL/XPU evidence base — `sycl-tla`, `sycl-compiler`, and the
  XPU/IPEX/oneAPI work inside `pytorch`, `vllm`, `sglang`, `tgi`, `transformers`, `diffusers`.
- **AMD** dominates ROCm — all of `rccl`, plus AMD kernel/CI work in `sglang`, `pytorch`, `vllm`,
  `jax`, `transformers`, `diffusers`, `xformers`, `flash-attention`.
- **NVIDIA** authors cluster in the CUDA-feature findings (`nccl`, `cutlass`, `cuda-tile`,
  `flash-attention` CuTe kernels) — the "CUDA features" category of the task.
- **DeepSeek** and **Tencent** (`qq.com`) supply the MoE/expert-parallel and SageAttention kernels.
- **Google** authors cluster on TPU/XLA and Triton-codegen findings (`jax`, `tensorflow`).
- Vendor-neutral contributors (GitHub-noreply / personal domains) carry a large share of the
  serving-stack backends (`vllm`, `sglang`, `xformers`, `diffusers`), which is where community
  AMD/Ascend/NVIDIA ports land.
