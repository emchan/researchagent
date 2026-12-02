# Authors of Non-CUDA / CUDA-Backend Work

This document records the people behind the 492 findings in `findings.db`: who they are, which
projects they touched, their (inferred) affiliation, the languages each project is written in, and
what they are notable for.

**Method / caveats**
- Author name, e-mail and date were read from the commits recorded in `findings.db`
  (`git show -s --format=%an|%ae|%aI <commit_id>`), so every row is tied to a real commit hash.
- **Affiliation is inferred from the commit e-mail domain.** Contributors using
  `users.noreply.github.com` or a personal domain are listed as unaffiliated unless a second
  commit used a corporate address. Real employers may differ.
- Mirror/automation identities appear in these histories and are *not* independent people:
  `A. Unique TensorFlower` (Google→GitHub mirror for TensorFlow), `jax authors` (JAX merge
  commits), `PyTorch MergeBot`, `sglang-bot`, `metamergebot`, `dependabot[bot]`.
- Languages are a file census of each repository (`git ls-files` extension counts), not of the
  individual's own code.
- 314 distinct author identities contributed the 492 findings; only 8 span ≥2 projects, which
  shows backend work is organised per-vendor rather than per-person.

## Affiliation rollup

| Affiliation | Findings | Distinct authors | Main projects | Main backends |
|--|--:|--:|---|---|
| GitHub (unspecified) | 103 | 79 | vllm, xformers, transformers, diffusers | cuda, rocm, tpu, neuron |
| independent/unspecified | 99 | 55 | thunderkittens, pytorch, deepspeed, sageattention | cuda, rocm, metal, dml |
| Intel | 71 | 36 | sycl-compiler, sycl-tla, tgi, transformers | sycl, xpu, oneapi, hpu |
| AMD | 50 | 40 | rccl, sglang, pytorch, jax | rocm |
| NVIDIA | 36 | 22 | nccl, cuda-tile, cutlass, llama-cpp | cuda, vulkan, cpu |
| Google | 25 | 16 | jax, tensorflow | triton, cpu, cuda, vulkan |
| Tencent | 15 | 11 | deepspeed, sageattention, sglang, deep-ep | cuda, npu, rocm, musa |
| Meta | 14 | 11 | pytorch, xformers, triton | cuda, rocm, cpu |
| independent | 12 | 5 | llama-cpp, tgi, sycl-tla | sycl, cuda, rocm, metal |
| DeepSeek | 12 | 2 | deep-ep, deep-gemm | cuda |
| Microsoft | 7 | 2 | directml | dml |
| OpenAI | 5 | 2 | triton | cuda, cpu |
| Microsoft (outlook) | 5 | 4 | sglang, deepspeed, vllm | cuda, xpu, musa |
| Hugging Face | 4 | 3 | llama-cpp, transformers, tgi | webgpu, metal, neuron |
| Mindcharger/Nebius | 4 | 1 | megakernels | cuda |
| independent (163.com) | 3 | 3 | deepspeed, sageattention, cutlass | cuda, metal |
| Together AI | 3 | 1 | thunderkittens | cuda |
| TensorFlow (Google) | 2 | 1 | tensorflow | vulkan, metal |

## Top contributors

| # | Author | Affiliation (from commit e-mail) | Projects (findings) | Backends | Findings | Active window |
|--:|---|---|---|---|--:|---|
| 1 | Wang, Yi | Intel | tgi×13, diffusers×2, transformers×1 | xpu, hpu, ipex, oneapi | 16 | 2024-10-30 → 2026-11-02 |
| 2 | Stuart Sul | independent/unspecified | thunderkittens×14 | cuda, cpu | 14 | 2025-10-09 → 2026-08-18 |
| 3 | Diego Caballero | NVIDIA | cuda-tile×8 | cuda | 8 | 2025-12-17 → 2026-11-06 |
| 4 | Chenggang Zhao | DeepSeek | deep-gemm×4, deep-ep×3 | cuda | 7 | 2025-04-07 → 2026-10-14 |
| 5 | Justin Stoecker | Microsoft | directml×6 | dml | 6 | 2021-01-04 → 2024-08-21 |
| 6 | Mohit Sharma | independent/unspecified | tgi×6 | rocm | 6 | 2024-12-18 → 2025-04-07 |
| 7 | Venus-Tzz | Tencent | deepspeed×5 | npu | 5 | 2026-09-18 → 2026-11-10 |
| 8 | jiqing-feng | Intel | transformers×3, diffusers×2 | xpu, cuda, cpu | 5 | 2026-05-06 → 2026-11-20 |
| 9 | Shangyan Zhou | DeepSeek | deep-ep×5 | cuda | 5 | 2025-07-11 → 2025-09-25 |
| 10 | Artur Gainullin | Intel | sycl-compiler×4 | sycl | 4 | 2026-10-01 → 2026-11-09 |
| 11 | jax authors | Google | jax×4 | tpu, triton, cuda | 4 | 2026-09-16 → 2026-11-30 |
| 12 | BADAOUI Abdennacer | GitHub (unspecified) | transformers×3, diffusers×1 | rocm | 4 | 2026-08-14 → 2026-11-26 |
| 13 | Jingya HUANG | GitHub (unspecified) | diffusers×4 | neuron, tpu | 4 | 2026-08-19 → 2026-10-28 |
| 14 | Qianfeng | AMD | xformers×4 | rocm | 4 | 2025-03-06 → 2025-07-10 |
| 15 | jason-huang03 | independent/unspecified | sageattention×4 | cuda, triton | 4 | 2024-11-11 → 2024-11-17 |
| 16 | Jordan Juravsky | Mindcharger/Nebius | megakernels×4 | cuda | 4 | 2025-05-27 → 2025-05-28 |
| 17 | taozha2 | Intel | sycl-tla×3 | sycl | 3 | 2026-05-11 → 2026-08-10 |
| 18 | Jiexin-Zheng | Intel | sycl-tla×3 | sycl | 3 | 2026-05-13 → 2026-11-20 |
| 19 | Pascal | independent | llama-cpp×3 | metal, rocm, cuda | 3 | 2026-11-29 → 2026-11-30 |
| 20 | Fabio Riccardi | Google | tensorflow×3 | vulkan | 3 | 2020-03-31 → 2020-09-10 |
| 21 | Nikita Shulga | independent/unspecified | pytorch×3 | metal, cpu | 3 | 2026-11-05 → 2026-11-27 |
| 22 | Bin Bao | Meta | pytorch×3 | cuda | 3 | 2026-11-13 → 2026-11-13 |
| 23 | Frank Lin | independent/unspecified | pytorch×3 | cuda | 3 | 2026-07-07 → 2026-10-13 |
| 24 | Lei Zhang | independent/unspecified | triton×3 | rocm | 3 | 2026-09-01 → 2026-11-14 |
| 25 | Keren Zhou | OpenAI | triton×3 | cuda | 3 | 2025-10-28 → 2026-08-11 |
| 26 | Ma, Guokai | independent/unspecified | deepspeed×3 | xpu, ipex | 3 | 2026-03-02 → 2026-11-15 |
| 27 | kaixuanliu | Intel | transformers×2, diffusers×1 | xpu | 3 | 2025-10-24 → 2026-11-27 |
| 28 | Daniël de Kok | independent | tgi×3 | cuda | 3 | 2025-01-17 → 2025-09-08 |
| 29 | Jeremy Reizenstein | GitHub (unspecified) | xformers×3 | triton | 3 | 2025-03-16 → 2025-12-25 |
| 30 | Michael Melesse | independent/unspecified | flash-attention×3 | rocm, triton | 3 | 2026-06-02 → 2026-09-22 |
| 31 | Qi Yuhang | GitHub (unspecified) | cutlass×3 | cuda | 3 | 2025-10-22 → 2026-01-23 |
| 32 | RunguoLi | independent/unspecified | nccl×3 | cuda | 3 | 2026-09-21 → 2026-09-21 |
| 33 | Kamil Iskra | NVIDIA | nccl×3 | cuda | 3 | 2026-10-04 → 2026-10-27 |
| 34 | Dylan Lim | Together AI | thunderkittens×3 | cuda | 3 | 2026-09-10 → 2026-09-12 |
| 35 | Luo Yu | Intel | sycl-tla×2 | sycl | 2 | 2026-05-27 → 2026-08-11 |
| 36 | Marcin Spoczynski | independent | sycl-tla×2 | sycl | 2 | 2026-05-29 → 2026-06-25 |
| 37 | Krzysztof Filipek | Intel | sycl-compiler×2 | sycl | 2 | 2026-10-14 → 2026-11-25 |
| 38 | Dounia Khaldi | Intel | sycl-compiler×2 | amx | 2 | 2026-10-21 → 2026-11-30 |
| 39 | Jeff Bolz | NVIDIA | llama-cpp×2 | vulkan | 2 | 2026-11-30 → 2026-11-30 |
| 40 | Xuan-Son Nguyen | Hugging Face | llama-cpp×2 | webgpu | 2 | 2026-11-29 → 2026-11-30 |

## Cross-project contributors

| Author | Findings | Projects | Backends | Contact domain |
|---|--:|---|---|---|
| Wang, Yi | 16 | tgi (13), diffusers (2), transformers (1) | xpu, hpu, ipex, oneapi | intel.com |
| Chenggang Zhao | 7 | deep-gemm (4), deep-ep (3) | cuda | deepseek.com |
| jiqing-feng | 5 | transformers (3), diffusers (2) | xpu, cpu, cuda | intel.com |
| BADAOUI Abdennacer | 4 | transformers (3), diffusers (1) | rocm | GitHub (AMD CI owner) |
| kaixuanliu | 3 | transformers (2), diffusers (1) | xpu | intel.com |
| Levon Ter-Grigoryan | 2 | jax (1), tensorflow (1) | triton, cuda | google.com |
| drbh (David Holtz) | 2 | transformers (1), diffusers (1) | rocm, cuda | gmail |
| Alvaro Moran | 2 | transformers (1), tgi (1) | tpu, neuron | GitHub |

`Wang, Yi` (Intel) is the single most cross-cutting contributor: the Intel XPU/oneAPI/IPEX work in
TGI (`6a2fa835` XCCL for XPU, `f6005d68` XPU LoRA, `6685e8fc` oneAPI image), Diffusers
(`1e004eb6e` XPU tensor parallelism, `bb56997d4`) and Transformers (`7db0255f5`).

## Per-project leads and languages

| Project | Findings | Lead authors (count) | Dominant affiliations | Primary languages |
|--|--:|---|---|---|
| cuda-tile | 9 | Diego Caballero (8), Brunno Goldstein (1) | NVIDIA×9 | C++, C/C++ header, Text, Python |
| cutlass | 18 | Qi Yuhang (3), aragorn-guan (2), Sreeram Vennam (2) | GitHub (unspecified)×8, NVIDIA×6, independent/unspecified×3 | CUDA, Python, C/C++ header, C++ |
| deep-ep | 18 | Shangyan Zhou (5), Chenggang Zhao (3), fzyzcjy (1) | DeepSeek×8, GitHub (unspecified)×6, Tencent×2 | CUDA, Python, C++, Text |
| deep-gemm | 16 | Chenggang Zhao (4), Ray Wang (2), Zhean Xu (2) | GitHub (unspecified)×6, DeepSeek×4, NVIDIA×2 | CUDA, C++, Python, Shell |
| deepspeed | 25 | Venus-Tzz (5), Ma, Guokai (3), Hangsong Gu (2) | independent/unspecified×10, Tencent×6, GitHub (unspecified)×4 | Python, Docs, C/C++ header, C++ |
| diffusers | 21 | Jingya HUANG (4), Sylvan Liu (2), Wang, Yi (2) | GitHub (unspecified)×9, Intel×5, independent/unspecified×5 | Python, Docs, Text, YAML |
| directml | 20 | Justin Stoecker (6), Patrice Vignola (2), Christian Larson (2) | Microsoft×7, independent/unspecified×6, GitHub (unspecified)×4 | Python, C/C++ header, C++, Docs |
| flash-attention | 18 | Michael Melesse (3), Johnson (1), Hosang Yoon (1) | independent/unspecified×9, GitHub (unspecified)×7, AMD×1 | CUDA, Python, YAML, C/C++ header |
| jax | 22 | jax authors (4), magaonka-amd (2), Gulsum Gudukbay Akbulut (2) | Google×14, AMD×6, Intel×1 | Python, Docs, C++, C/C++ header |
| llama-cpp | 17 | Pascal (3), Jeff Bolz (2), Xuan-Son Nguyen (2) | independent×5, independent/unspecified×3, NVIDIA×2 | C++, TS, C/C++ header, CUDA |
| megakernels | 4 | Jordan Juravsky (4) | Mindcharger/Nebius×4 | Python, CUDA, Docs |
| nccl | 18 | RunguoLi (3), Kamil Iskra (3), Justus Calvin (2) | NVIDIA×14, independent/unspecified×4 | C/C++ header, C++, Python, Docs |
| pytorch | 36 | Nikita Shulga (3), Bin Bao (3), Frank Lin (3) | Meta×11, independent/unspecified×10, AMD×6 | Python, C++, C/C++ header, Docs |
| rccl | 19 | mberenjk (2), prasanna-amd (2), Nusrat Islam (2) | AMD×11, GitHub (unspecified)×6, Pensando/AMD×2 | C/C++ header, C++, Python, Text |
| sageattention | 15 | jason-huang03 (4), Nicholas Kwan (2), hejun01 (1) | independent/unspecified×9, Tencent×3, corp.netease.com×1 |  |
| sglang | 27 | Kevin Mi (2), jacky.cheng (2), Xinyu Jiang (1) | AMD×7, GitHub (unspecified)×6, Intel×4 | Python, Rust, CUDA, JSX |
| sycl-compiler | 16 | Artur Gainullin (4), Krzysztof Filipek (2), Dounia Khaldi (2) | Intel×16 | C++, C/C++ header, C, ASM |
| sycl-tla | 18 | taozha2 (3), Jiexin-Zheng (3), Luo Yu (2) | Intel×13, GitHub (unspecified)×3, independent×2 | C++, C/C++ header, JS, Python |
| tensorflow | 20 | Fabio Riccardi (3), A. Unique TensorFlower (2), Christian Sigg (2) | Google×11, AMD×3, Intel×3 | C++, C/C++ header, Python, Docs |
| tgi | 27 | Wang, Yi (13), Mohit Sharma (6), Daniël de Kok (3) | Intel×13, independent/unspecified×6, independent×5 | Python, Rust, Docs, CUDA |
| thunderkittens | 19 | Stuart Sul (14), Dylan Lim (3), nashbrown (2) | independent/unspecified×15, Together AI×3, GitHub (unspecified)×1 | CUDA, Python, Docs, YAML |
| transformers | 22 | BADAOUI Abdennacer (3), jiqing-feng (3), Kashif Rasul (2) | GitHub (unspecified)×9, Intel×6, independent/unspecified×5 | Python, Docs, YAML, Text |
| triton | 22 | Lei Zhang (3), Keren Zhou (3), PMylon (2) | independent/unspecified×7, AMD×5, OpenAI×5 | Python, C++, C/C++ header, Text |
| vllm | 27 | big_yellow_duck (2), Chaojun Zhang (2), Shanshan Shen (1) | GitHub (unspecified)×13, AMD×5, Intel×3 | Python, YAML, Rust, Docs |
| xformers | 18 | Qianfeng (4), Jeremy Reizenstein (3), danthe3rd (2) | GitHub (unspecified)×11, AMD×4, Meta×2 | Python, YAML, Docs, Text |

## Notable individuals and what they did

- **Stuart Sul** (ThunderKittens, 14 findings) — owns the tile-primitive layer: SM120 support
  (`d60dc325`), ARM-CPU compatibility (`02e9acbd`), pinned host memory (`41f4c2a7`), TMA
  descriptor prefetch (`7c60e091`), cluster sync primitives (`82628bee`), NVRTC/CUDA-13 fixes.
- **Keren Zhou** (Triton, 3) — Proton profiler + CUDA-graph tracing work: multi-stream AMD graph
  test (`c57bf6d2c`), GC-during-capture fix (`758c62f22`), vLLM-compatible graph tracing for
  expert parallelism (`3c2e6f87d`).
- **Qianfeng Zhang** (AMD, xFormers, 4) — maintains the AMD memory-efficient attention kernels
  upstreamed into xFormers (`9a2cd3ef` prefetch pipeline, `836cd905`, `baf5eb1f`, `528e5ae2`).
- **Venus-Tzz** (Ascend, DeepSpeed, 5) — all the recorded Huawei NPU kernel work: graph ops
  (`478228b64`), CANN pinned-host registration (`0ca14e831`), FusedLion/LAMB/Quantizer
  (`2b14a066b`), RoPE/KV-cache correctness (`a7c01f574`), LAMB+int4/int8 dequant fix (`f7a717775`).
- **Mohit Sharma** (ROCm, TGI, 6) — ported FP8 KV cache, Marlin/MoE kernels and flash-decoding to
  ROCm in TGI (`c20025db`, `e07acc7f`, `880ab9c2`, `8f66d323`, `c07a2cc8`).
- **Justin Stoecker** (Microsoft, DirectML, 6) — DML graph compilation / device work
  (`61a1a5085` CompileGraph, `32e3d1295` serialized graphs, quantized conv ops).
- **Jeff Bolz** (NVIDIA, llama.cpp, 2) + **Pascal** (independent, 3) + **cwriter** (2, SYCL) +
  **Xuan-Son Nguyen** (Hugging Face, 2, WebGPU) — llama.cpp's multi-backend spread: one Vulkan
  maintainer, one Metal/CUDA contributor, one SYCL contributor, one WebGPU contributor.
- **Artur Gainullin / Krzysztof Filipek / Dounia Khaldi** (Intel, sycl-compiler) — SYCL graph
  record-replay, USM APIs and AMX/Joint-Matrix respectively.
- **taozha2 / Jiexin-Zheng / Luo Yu / Marcin Spoczynski** (Intel + independent, sycl-tla) — the
  BMG GEMM regression fix, Xe arch load fixes, FMHA LSE output and the CUTLASS→SYCL rebase.
- **Shangyan Zhou** (DeepSeek, deep-ep, 5) and **Chenggang Zhao** (DeepSeek, 7 across DeepEP +
  DeepGEMM) — the EP/collective kernel line (cuMem cross-process sharing, CUDA-graph dispatch).
- **Diego Caballero** (NVIDIA, cuda-tile, 8) — owns the CUDA Tile IR release/LLVM-sync cadence.
- **Nikita Shulga** (pytorch, 3) — the MPS/Metal attention exposure (`83e3e8add0d`), AArch64
  oneDNN default (`c38c89461d5`) and macOS wheel changes.
- **Bin Bao** (Meta, pytorch, 3) — the AOTInductor CUDA-graph runtime (`84d2ed18688`,
  `53b8994d96a`, `e361c411356`).
- **Jordan Juravsky / Benjamin Spector** (Nebius-Mindcharger / Stanford, megakernels) — the
  persistent-megakernel line built on ThunderKittens.

## Reading the affiliation signal

- **Intel** dominates the SYCL/XPU evidence base (71 findings: `sycl-tla`, `sycl-compiler`, and the
  XPU/IPEX/oneAPI work inside `pytorch`, `vllm`, `sglang`, `tgi`, `transformers`, `diffusers`).
- **AMD** dominates ROCm (50 findings: `rccl` entirely, plus `sglang`, `pytorch`, `vllm`, `jax`,
  `transformers` ROCm CI/kernel work).
- **NVIDIA** authors cluster in the CUDA-feature findings (`nccl`, `cutlass`, `cuda-tile`,
  `flash-attention` CuTe kernels) — the "CUDA features" category of the task.
- **DeepSeek** and **Tencent** (qq.com) supply the MoE/expert-parallel and SageAttention kernels.
- **Google** authors cluster on TPU/XLA and Triton-codegen findings (`jax`, `tensorflow`).
- Vendor-neutral contributors (GitHub-noreply / gmail) carry a large share of the serving-stack
  backends (`vllm`, `sglang`, `xformers`, `diffusers`), which is where community AMD/Ascend/NVIDIA
  ports land.
