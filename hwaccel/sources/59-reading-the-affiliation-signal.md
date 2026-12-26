# Reading the affiliation signal [#](#reading-the-affiliation-signal)
- **Intel** dominates the SYCL/XPU evidence base — `sycl-tla`, `sycl-compiler`, and the
XPU/IPEX/oneAPI work inside `pytorch`, `vllm`, `sglang`, `tgi`, `transformers`, `diffusers`.

- **AMD** dominates ROCm — all of `rccl`, plus AMD kernel/CI work in `sglang`, `pytorch`, `vllm`,
`jax`, `transformers`, `diffusers`, `xformers`, `flash-attention`.

- **NVIDIA** authors cluster in the CUDA-feature findings (`nccl`, `cutlass`, `cuda-tile`,
`flash-attention` CuTe kernels) — the "CUDA features" category of the task.

- **DeepSeek** and **Tencent** (`qq.com`) supply the MoE/expert-parallel and SageAttention kernels.- **Google** authors cluster on TPU/XLA and Triton-codegen findings (`jax`, `tensorflow`).- Vendor-neutral contributors (GitHub-noreply / personal domains) carry a large share of the
serving-stack backends (`vllm`, `sglang`, `xformers`, `diffusers`), which is where community AMD/Ascend/NVIDIA ports land.
<div class="takeaways"><strong>Takeaways — Authors</strong>- Authorship and maintenance activity signal which backends are actively sustained.- Single-maintainer backends carry bus-factor risk for production use.- Treat author counts as maintenance evidence, not quality scores.</div></div></section>
<section class="panel" id="dependencies"><div class="doc"><h1 id="ai-dependency-resolution">AI Dependency Resolution <a class=perma href="#ai-dependency-resolution" title="Link to this section" aria-label="Permalink to this section">#</a></h1>
This document resolves, for each cloned project, the declared dependency tree and records the **AI-related** projects in it. For every project it notes the manifest(s) inspected, the relevant version constraints, and which dependency (or vendored subtree) is the source of the embedded AI kernels/library.

All paths are relative to the repository root. Repositories are cloned under `git-repos/`. The commit-level evidence for each dependency claim is in [`findings.db`](findings.db) / [`findings.md`](docs/findings.html); the kernel files each dependency contributes are catalogued in [`kernels.md`](docs/kernels.html).

Legend: **★** = dependency that supplies the project's embedded AI kernels; **backend** = the non-CUDA (or CUDA) runtime it targets.

<hr>
