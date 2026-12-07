# Dependency Infographic — Cloned AI Projects and Their Kernels

Rendered image: **[`docs/infographic.png`](infographic.png)** (vector twin:
[`docs/infographic.svg`](infographic.svg)).  
Edges come from [`docs/dependencies.md`](dependencies.md); the kernel inventory is
[`docs/kernels.md`](kernels.md); the underlying commit evidence is
[`docs/findings.md`](findings.md) / [`findings.db`](../findings.db).

![Dependency infographic: Mermaid lineage tree plus backend-coverage heatmap](infographic.png)

## Panel A — lineage & kernel embedding (Mermaid source, Graphviz render)

Read the arrows as "depends on / embeds". Dotted arrows are shared-codebase lineage (forks):
CUTLASS → **sycl-tla**, NCCL → **rccl**, ThunderKittens → **megakernels**, LLVM/MLIR →
**triton / sycl-compiler / cuda-tile**.

```mermaid
graph TD
  classDef fork fill:#7f4f24,color:#fff,stroke:#3e2712,stroke-width:2px
  classDef lib fill:#1f3b5c,color:#fff,stroke:#0d1b2a
  classDef serv fill:#2d6a4f,color:#fff,stroke:#143225
  classDef base fill:#5a189a,color:#fff,stroke:#2d0a54

  LLVM["LLVM / MLIR"]:::base
  CUTLASS["CUTLASS<br/>CuTe C++ templates"]:::fork
  NCCL["NCCL<br/>LL / LL128 / Simple / symmetric"]:::fork
  TK["ThunderKittens<br/>tile primitives"]:::fork

  SYCLC["sycl-compiler<br/>(intel/llvm)"]:::base
  TRITON["Triton<br/>nvidia + amd backends"]:::base
  CTILE["CUDA Tile IR"]:::base
  STLA["SYCL-TLA<br/>CUTLASS → SYCL/Xe"]:::fork
  RCCL["RCCL<br/>NCCL → ROCm"]:::fork
  DGEMM["DeepGEMM<br/>SM90/SM100 FP8/FP4"]:::fork
  FA["FlashAttention<br/>FA2/FA3/FA4"]:::fork
  XF["xFormers"]:::lib
  SAGE["SageAttention<br/>INT8/FP8/FP4"]:::lib
  MK["MegaKernels<br/>persistent kernel"]:::lib
  DEEPEP["DeepEP<br/>EP dispatch/combine"]:::lib
  MSCCL["MSCCL<br/>XML/MSCCLang custom algorithms"]:::lib

  PT["PyTorch"]:::serv
  TF["TensorFlow"]:::serv
  JAX["JAX"]:::serv
  DS["DeepSpeed"]:::serv
  HF["Transformers"]:::serv
  DIF["Diffusers"]:::serv
  VLLM["vLLM"]:::serv
  SGL["SGLang"]:::serv
  TGI["TGI"]:::serv
  LLAMA["llama.cpp / ggml"]:::serv
  DML["DirectML"]:::serv

  LLVM --> TRITON
  LLVM --> SYCLC
  LLVM --> CTILE
  CUTLASS -. "fork" .-> STLA
  NCCL -. "fork" .-> RCCL
  TK -. "submodule" .-> MK
  CUTLASS --> DGEMM
  CUTLASS --> FA
  CUTLASS --> PT
  CUTLASS --> VLLM
  CUTLASS --> SGL
  CUTLASS --> XF
  NCCL --> DEEPEP
  NCCL --> MSCCL
  NCCL --> PT
  NCCL --> DS
  TRITON --> PT
  TRITON --> VLLM
  TRITON --> SGL
  TRITON --> DS
  TRITON --> JAX
  SYCLC --> STLA
  FA --> PT
  FA --> VLLM
  FA --> HF
  XF --> VLLM
  SAGE --> SGL
  DEEPEP --> VLLM
  DEEPEP --> SGL
  DGEMM --> SGL
  DGEMM --> HF
  PT --> TF
  PT --> HF
  PT --> VLLM
  PT --> SGL
  PT --> TGI
  PT --> DS
  PT --> DIF
  PT --> XF
  PT --> FA
  PT --> SAGE
  PT --> DEEPEP
  PT --> MK
  HF --> DIF
  HF --> VLLM
  HF --> SGL
  HF --> TGI
  DS --> HF
```

### What the tree says

1. **CUTLASS is the spine.** `pytorch` (vendored `third_party/cutlass`), `xformers`,
   `flash-attention`, `vllm` and `sglang` (`nvidia-cutlass-dsl`) all embed it, and `sycl-tla` is a
   literal fork retargeted to SYCL/Xe — the clearest "CUDA library → non-CUDA hardware" lineage in
   the set (`sycl-tla` findings `055a0427` rebase-to-Intel-first, `d54352df` Crescent Island import,
   `f69bcdfb` BMG G31 support).
2. **NCCL forks to AMD.** `rccl` keeps `prims_ll/ll128/simple` and adds ROCm-only `alltoall_gda.h`
   (rocSHMEM GPUDirect-Async, `27648b0`), `alltoall_pivot.h`, `msccl_kernel_impl.h`, AINIC
   (`9f4651f`) and DMABUF handling (`9a443f3`, `3d4813d`). **MSCCL** is the CUDA-side
   counterpart: it keeps NCCL's primitives and adds an XML/MSCCLang algorithm interpreter
   (`msccl_interpreter.h`), but has no ROCm/SYCL path, so it is a CUDA communication baseline.
3. **Three projects sit on LLVM/MLIR**: `triton` (with `third_party/{nvidia,amd}` backends),
   `sycl-compiler` (= `intel/llvm`) and `cuda-tile` (CUDA Tile IR dialect) — the compiler layer
   where non-CUDA codegen is added.
4. **ThunderKittens → MegaKernels** (git submodule): the persistent-megakernel demos are built on
   the tile primitives (`megakernels` `f1983a8`).
5. **Everything funnels into PyTorch.** `transformers`, `diffusers`, `deepspeed`, `tgi`, `vllm`,
   `sglang` all resolve to PyTorch, which is why every vendor's kernel work lands there
   (`aten/src/ATen/native/{cuda,hip,mps,vulkan,xpu,cpu}` + pinned `third_party/xpu`).

## Panel B — backend coverage per project

A heat table of the 686 rows in `findings.db` (`select project, backend, count(*)`): blue = CUDA
(the CUDA-feature / CUDA-bug category), green = non-CUDA backends, amber = portable codegen
(Triton) and CPU/SIMD. Totals per project: pytorch 52, llama-cpp 51, vllm 39, sglang 34, tgi 34, tensorflow 30, deepspeed 26, sycl-compiler 26, transformers 26, jax 22, triton 22, diffusers 21, directml 20, rccl 19, thunderkittens 19, cutlass 18, deep-ep 18, flash-attention 18, nccl 18, sycl-tla 18, xformers 18, deep-gemm 16, sageattention 15, msccl 12, cuda-tile 9, megakernels 4.

Totals per backend: cuda 195, rocm 112, sycl 35, xpu 34, amx 33, opencl 25, vulkan 25, cpu 23, ipex 21, dml 20, metal 18, triton 16, npu 10, tpu 10, neuron 7, hpu 5, musa 5, oneapi 5, webgpu 3, mlu 1, onnx 1, openvino 1.

```sql
-- reproduce Panel B
select project, backend, count(*) from findings group by project, backend order by project, count(*) desc;
```

## How this was rendered

The lineage tree is rendered with Graphviz (`dot`) from the same node/edge list as the Mermaid
source above, and the two panels are composited into `docs/infographic.png` at 2420×2390:

```bash
# 1) dependency tree (Graphviz), 2) heatmap (headless Chromium), 3) composite
dot -Tsvg docs/.infographic/tree.dot -o docs/infographic.svg
python3 docs/.infographic/make_panel_b.py
chromium --headless=new --window-size=2420,1800 \
     --screenshot=docs/.infographic/hm.png file://$PWD/docs/.infographic/panel_b.html
convert docs/.infographic/hm.png -trim +repage docs/.infographic/hm_trim.png
chromium --headless=new --window-size=2427,2700 \
     --screenshot=docs/.infographic/final.png file://$PWD/docs/.infographic/compose.html
convert docs/.infographic/final.png -trim +repage docs/infographic.png
```

The Mermaid source and the Panel-B table generator are kept in `docs/.infographic/` so the image can
be regenerated from `findings.db` without redoing the analysis.
