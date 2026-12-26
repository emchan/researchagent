# Panel A — lineage & kernel embedding (Mermaid source, Graphviz render) [#](#panel-a--lineage--kernel-embedding-mermaid-source-graphviz-render)
Read the arrows as "depends on / embeds". Dotted arrows are shared-codebase lineage (forks): CUTLASS → **sycl-tla**, NCCL → **rccl**, ThunderKittens → **megakernels**, LLVM/MLIR → **triton / sycl-compiler / cuda-tile**.

<code><span class="tok-kw">graph</span> TD
  classDef fork fill:#7f4f24,color:#fff,stroke:#3e2712,stroke-width:2px
  classDef lib fill:#1f3b5c,color:#fff,stroke:#0d1b2a
  classDef serv fill:#2d6a4f,color:#fff,stroke:#143225
  classDef base fill:#5a189a,color:#fff,stroke:#2d0a54

  LLVM[<span class="tok-str">"LLVM / MLIR"</span>]:::base
  CUTLASS[<span class="tok-str">"CUTLASS<br/>CuTe C++ templates"</span>]:::fork
  NCCL[<span class="tok-str">"NCCL<br/>LL / LL128 / Simple / symmetric"</span>]:::fork
  TK[<span class="tok-str">"ThunderKittens<br/>tile primitives"</span>]:::fork

  SYCLC[<span class="tok-str">"sycl-compiler<br/>(intel/llvm)"</span>]:::base
  TRITON[<span class="tok-str">"Triton<br/>nvidia + amd backends"</span>]:::base
  CTILE[<span class="tok-str">"CUDA Tile IR"</span>]:::base
  STLA[<span class="tok-str">"SYCL-TLA<br/>CUTLASS → SYCL/Xe"</span>]:::fork
  RCCL[<span class="tok-str">"RCCL<br/>NCCL → ROCm"</span>]:::fork
  DGEMM[<span class="tok-str">"DeepGEMM<br/>SM90/SM100 FP8/FP4"</span>]:::fork
  FA[<span class="tok-str">"FlashAttention<br/>FA2/FA3/FA4"</span>]:::fork
  XF[<span class="tok-str">"xFormers"</span>]:::lib
  SAGE[<span class="tok-str">"SageAttention<br/>INT8/FP8/FP4"</span>]:::lib
  MK[<span class="tok-str">"MegaKernels<br/>persistent kernel"</span>]:::lib
  DEEPEP[<span class="tok-str">"DeepEP<br/>EP dispatch/combine"</span>]:::lib
  MSCCL[<span class="tok-str">"MSCCL<br/>XML/MSCCLang custom algorithms"</span>]:::lib

  PT[<span class="tok-str">"PyTorch"</span>]:::serv
  TF[<span class="tok-str">"TensorFlow"</span>]:::serv
  JAX[<span class="tok-str">"JAX"</span>]:::serv
  DS[<span class="tok-str">"DeepSpeed"</span>]:::serv
  HF[<span class="tok-str">"Transformers"</span>]:::serv
  DIF[<span class="tok-str">"Diffusers"</span>]:::serv
  VLLM[<span class="tok-str">"vLLM"</span>]:::serv
  SGL[<span class="tok-str">"SGLang"</span>]:::serv
  TGI[<span class="tok-str">"TGI"</span>]:::serv
  LLAMA[<span class="tok-str">"llama.cpp / ggml"</span>]:::serv
  DML[<span class="tok-str">"DirectML"</span>]:::serv

  LLVM <span class="tok-op">--></span> TRITON
  LLVM <span class="tok-op">--></span> SYCLC
  LLVM <span class="tok-op">--></span> CTILE
  CUTLASS -. <span class="tok-str">"fork"</span> .-> STLA
  NCCL -. <span class="tok-str">"fork"</span> .-> RCCL
  TK -. <span class="tok-str">"submodule"</span> .-> MK
  CUTLASS <span class="tok-op">--></span> DGEMM
  CUTLASS <span class="tok-op">--></span> FA
  CUTLASS <span class="tok-op">--></span> PT
  CUTLASS <span class="tok-op">--></span> VLLM
  CUTLASS <span class="tok-op">--></span> SGL
  CUTLASS <span class="tok-op">--></span> XF
  NCCL <span class="tok-op">--></span> DEEPEP
  NCCL <span class="tok-op">--></span> MSCCL
  NCCL <span class="tok-op">--></span> PT
  NCCL <span class="tok-op">--></span> DS
  TRITON <span class="tok-op">--></span> PT
  TRITON <span class="tok-op">--></span> VLLM
  TRITON <span class="tok-op">--></span> SGL
  TRITON <span class="tok-op">--></span> DS
  TRITON <span class="tok-op">--></span> JAX
  SYCLC <span class="tok-op">--></span> STLA
  FA <span class="tok-op">--></span> PT
  FA <span class="tok-op">--></span> VLLM
  FA <span class="tok-op">--></span> HF
  XF <span class="tok-op">--></span> VLLM
  SAGE <span class="tok-op">--></span> SGL
  DEEPEP <span class="tok-op">--></span> VLLM
  DEEPEP <span class="tok-op">--></span> SGL
  DGEMM <span class="tok-op">--></span> SGL
  DGEMM <span class="tok-op">--></span> HF
  PT <span class="tok-op">--></span> TF
  PT <span class="tok-op">--></span> HF
  PT <span class="tok-op">--></span> VLLM
  PT <span class="tok-op">--></span> SGL
  PT <span class="tok-op">--></span> TGI
  PT <span class="tok-op">--></span> DS
  PT <span class="tok-op">--></span> DIF
  PT <span class="tok-op">--></span> XF
  PT <span class="tok-op">--></span> FA
  PT <span class="tok-op">--></span> SAGE
  PT <span class="tok-op">--></span> DEEPEP
  PT <span class="tok-op">--></span> MK
  HF <span class="tok-op">--></span> DIF
  HF <span class="tok-op">--></span> VLLM
  HF <span class="tok-op">--></span> SGL
  HF <span class="tok-op">--></span> TGI
  DS <span class="tok-op">--></span> HF</code></pre>
<a id="what-the-tree-says"></a>
## What the tree says [#](#what-the-tree-says)
- **CUTLASS is the spine.** `pytorch` (vendored `third_party/cutlass`), `xformers`,
<p>`flash-attention`, `vllm` and `sglang` (`nvidia-cutlass-dsl`) all embed it, and `sycl-tla` is a literal fork retargeted to SYCL/Xe — the clearest "CUDA library → non-CUDA hardware" lineage in the set (`sycl-tla` findings `055a0427` rebase-to-Intel-first, `d54352df` Crescent Island import, `f69bcdfb` BMG G31 support).

- **NCCL forks to AMD.** `rccl` keeps `prims_ll/ll128/simple` and adds ROCm-only `alltoall_gda.h`
(rocSHMEM GPUDirect-Async, `27648b0`), `alltoall_pivot.h`, `msccl_kernel_impl.h`, AINIC (`9f4651f`) and DMABUF handling (`9a443f3`, `3d4813d`). **MSCCL** is the CUDA-side counterpart: it keeps NCCL's primitives and adds an XML/MSCCLang algorithm interpreter (`msccl_interpreter.h`), but has no ROCm/SYCL path, so it is a CUDA communication baseline.

- **Three projects sit on LLVM/MLIR**: `triton` (with `third_party/{nvidia,amd}` backends),
`sycl-compiler` (= `intel/llvm`) and `cuda-tile` (CUDA Tile IR dialect) — the compiler layer where non-CUDA codegen is added.

- **ThunderKittens → MegaKernels** (git submodule): the persistent-megakernel demos are built on
the tile primitives (`megakernels` `f1983a8`).

- **Everything funnels into PyTorch.** `transformers`, `diffusers`, `deepspeed`, `tgi`, `vllm`,
`sglang` all resolve to PyTorch, which is why every vendor's kernel work lands there (`aten/src/ATen/native/{cuda,hip,mps,vulkan,xpu,cpu}` + pinned `third_party/xpu`).
