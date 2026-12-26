# Notable individuals and what they did [#](#notable-individuals-and-what-they-did)
- **Stuart Sul** (ThunderKittens) — owns the tile-primitive layer: SM120 support (`d60dc325`),
ARM-CPU compatibility (`02e9acbd`), pinned host memory (`41f4c2a7`), TMA descriptor prefetch (`7c60e091`), cluster sync primitives (`82628bee`), NVRTC/CUDA-13 fixes (`0230013a`).

- **Keren Zhou** (Triton) — Proton profiler + CUDA-graph tracing work: multi-stream AMD graph test
(`c57bf6d2c`), GC-during-capture fix (`758c62f22`), vLLM-compatible graph tracing for expert parallelism (`3c2e6f87d`).

- **Qianfeng Zhang** (AMD, xFormers) — maintains the AMD memory-efficient attention kernels
upstreamed into xFormers (`9a2cd3ef` prefetch pipeline, `836cd905`, `baf5eb1f`, `528e5ae2`).

- **Venus-Tzz** (Ascend, DeepSpeed) — the Huawei NPU kernel line: graph ops (`478228b64`), CANN
pinned-host registration (`0ca14e831`), FusedLion/LAMB/Quantizer (`2b14a066b`), RoPE/KV-cache correctness (`a7c01f574`), LAMB + int4/int8 dequant fix (`f7a717775`).

- **Mohit Sharma** (ROCm, TGI) — ported FP8 KV cache, Marlin/MoE kernels and flash-decoding to
ROCm (`c20025db`, `e07acc7f`, `880ab9c2`, `8f66d323`, `c07a2cc8`).

- **Justin Stoecker** (Microsoft, DirectML) — DML graph compilation/device work (`61a1a5085`
CompileGraph, `32e3d1295` serialized graphs) and quantized conv ops (`d1bb24b31`, `4d65cad0b`).

- **Wang, Yi** (Intel) — the most cross-cutting contributor: XPU/oneAPI/IPEX work across TGI
(`6a2fa835` XCCL, `f6005d68` XPU LoRA, `6685e8fc` oneAPI image), Diffusers (`1e004eb6e`, `bb56997d4`) and Transformers (`7db0255f5`).

- **llama.cpp's backend spread** — Jeff Bolz (NVIDIA, Vulkan: `779b413a6` FP8/scaled matmul),
Pascal (independent, CUDA/Metal/ROCm), cwriter (SYCL), Xuan-Son Nguyen (Hugging Face, WebGPU), each carrying a different backend's findings.

- **Artur Gainullin / Krzysztof Filipek** (Intel, sycl-compiler) — SYCL graph record-replay
(`51b7323ddc`, `74eda9c0f2`); **Dounia Khaldi** (Intel) — AMX/Joint-Matrix (`93d48619f1`, `c3c5d6383b`); **taozha2 / Jiexin-Zheng / Luo Yu** (Intel) and **Marcin Spoczynski** (independent) — the sycl-tla BMG GEMM regression, Xe load fixes and FMHA LSE output.

- **Shangyan Zhou** and **Chenggang Zhao** (DeepSeek) — the expert-parallel line across DeepEP and
DeepGEMM: cuMem cross-process sharing (`9249c25`), graph-safe dispatch (`92fe2de`, `a8299ca`), Mega-MoE/FP4 indexer (`7f2a703`), replay-safe split barriers (`5081f85`).

- **Diego Caballero** (NVIDIA, cuda-tile) — owns the CUDA Tile IR release/LLVM-sync cadence.- **Nikita Shulga** (PyTorch) — Metal SDPA exposure (`83e3e8add0d`), AArch64 oneDNN default
(`c38c89461d5`), macOS wheel/oneDNN build changes (`d5e5e58e1ef`, `1868c33e439`).

- **Bin Bao** (Meta, PyTorch) — the AOTInductor CUDA-graph runtime (`84d2ed18688`, `53b8994d96a`,
`e361c411356`).

- **Saeed Maleki** (Microsoft, MSCCL) — the custom-collective runtime: LL/LL128 and 2-D
hierarchical AllToAll (`e74fa51`, `10d847e`), runtime algorithm selection (`0e490fc`), scratch-pad preallocation (`84856d9`) and the half-precision/clipping fixes (`baa3a6e`, `b8d148f`); Yifan Xiong added the 2-D AllToAll and CUDA 11.6 device-link fix (`80ce192`).

- **Jordan Juravsky / Benjamin Spector** (Mindcharger-Nebius / Stanford) — the
persistent-megakernel line built on ThunderKittens (`f1983a8`, `d94e12c`).
