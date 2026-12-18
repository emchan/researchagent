# Non-CUDA Hardware Optimization: AI Repository Analysis

> **Stack level — SW:** researchagent uses agents to research how agents work, from agent to LLM to SW to HW to silicon, making cross-layer insights along the way. This subproject studies the **SW** layer: kernel libraries and serving stacks — the software layer between model and machine Level map: [Academy Ch. 0 — Anatomy of an agent viewed from each level](../academy/README.md).

> **Academy foundation:** New to the basics? Start with the [`academy`](../academy/README.md) subproject — Start at Ch. 2 (GPUs), Ch. 3 (numbers) and Ch. 6 (kernels/systems); the Kernel Academy track lives in the Academy now.


## Task

Analyze AI repositories to better understand how AI software projects are optimized for non-CUDA hardware.

The scope now runs one layer further down: how AI frameworks are accelerated with hardware through
libraries (NCCL, RCCL, oneCCL, DeepEP, DeepGEMM, ROCm, oneDNN, XLA, Triton) down to the device drivers,
command submission, doorbell, completion/interrupt path and accelerator hardware (NVIDIA, AMD, Intel,
Qualcomm, Arm Ethos-U, Habana, Rockchip, Moore Threads).
The Linux kernel's Compute Acceleration Framework (`DRM_ACCEL`) and its AI accelerator drivers
(AMD AI Engine XDNA, Intel NPU, Arm Ethos-U, Qualcomm Cloud AI, Rocket, HabanaLabs) are catalogued in
`docs/drivers.md` and the Linux-framework section of the [`academy`](../academy/README.md) Kernel Academy track.

## Shared scaffolding + cross-project references

Follow [REPORTING.md](../REPORTING.md) for shared report scaffolding; preserve local additions
and stricter checks in this README. Keep generated `index.html` self-contained, while linking
to sibling projects for canonical material rather than copying it.

- **[applications](../applications/README.md)** — concrete application + benchmark detail,
  including **AgentKernelArena**, coding agents, finding security bugs, generated-kernel
  optimization, verification, scoring, reliability, unseen generalization; `hwaccel` supplies
  kernel/backend evidence + repository findings.
- **[disruptive](../disruptive/README.md)** — horizon scan of generated-kernel + compiler +
  framework + accelerator + backend + repository trends; timeframe + likely impact + industry
  disruption + confidence; `hwaccel` checks actual repo + kernel + backend evidence + migration.
- **[llm](../llm/README.md)** — model-side inference, attention, quantization, KV-cache, MoE,
  model architecture, and LLM workload requirements; `hwaccel` supplies kernel/backend evidence.
- **[aihw](../aihw/README.md)** — hardware mechanisms, instruction shapes, memory, NICs,
  interconnects, NUMA, chiplets, packaging, power, reliability, and hardware manuals; `hwaccel`
  supplies real software dispatch, kernel, driver, and runtime findings.
- **[tensorverify](../tensorverify/README.md)** — formal correctness, instruction semantics,
  GEMM semantics, data movement, kernel fusion, memory ordering, coherence, data exclusivity,
  and verification gaps; `hwaccel` supplies repository testing, regression evidence, bugs, and
  hangs. Cross-reference `tensorverify`; don't replace repository findings with proof claims.
- **[isagent](../isagent/)** — descriptive ISA atlas: master component table, per-family/
  version cheat sheets, cross-ISA equivalents (MFMA vs WMMA vs WGMMA vs AMX vs SME …). `hwaccel`
  remains canonical for real kernel usage and dispatch evidence per backend; isagent cheat
  sheets cite hwaccel snippets/kernels where a family is actually used, instead of restating them.
- **[agentic-ecosystem](../agentic-ecosystem/README.md)** — agentic workloads, KV/memory,
  networking, rack/fleet, power/cost, reliability, vendor-choice, compliance, scenario, and
  strategic implications; `hwaccel` supplies per-backend kernel and repository coverage.

## Recipe

1. **Clone / update repositories.** Put the following AI software repositories into a folder
   called `git-repos`. If a repository is already cloned there, **pull it instead of re-cloning**
   so every analysis round works on up-to-date commit history.

   The following Bash snippet creates `git-repos` if needed, finds repositories that already
   contain Git metadata, and fast-forwards each existing clone when possible; it does not clone
   repositories that are missing.

   ```bash
   mkdir -p git-repos
   # fast-forward every existing clone in place; missing repos are cloned separately
   for g in git-repos/*/.git; do
     [ -e "$g" ] && git -C "$(dirname "$g")" pull --ff-only
   done
   ```

   The two depth-limited clones (`sycl-compiler`, `rccl`) also need
   `git fetch --unshallow` before full-history mining; `git pull --ff-only` keeps them current
   in the meantime.

   ### Frameworks
   - PyTorch
   - JAX
   - TensorFlow
   - DeepSpeed

   ### Inference engines & serving
   - vLLM
   - SGLang
   - TGI

   ### Runtimes & engines
   - llama.cpp
   - DirectML (Microsoft DirectML compute abstraction)

   ### Model libraries
   - Hugging Face Transformers
   - Diffusers

   ### Attention kernels
   - XFormers
   - SageAttention
   - Flash Attention

   ### Kernel libraries
   - CUTLASS
   - SYCL TLA (CUTLASS fork for SYCL)
   - Triton
   - CUDA Tile
   - DeepSeek Kernels

   ### Kernel benchmarks / test suites (standalone projects, not part of llama.cpp)
   - ThunderKittens
   - MegaKernels

   ### Compilers
   - SYCL compiler (see SYCL TLA for SYCL backend of the CUTLASS fork)
   - TorchTLX (Meta's TLX-backed PyTorch 2 Inductor templates and epilogue fusion; developed in
     the FBTriton fork, with bring-up scripts in `pytorch/tools/torchtlx` — no standalone clone)

   ### Communication
   - NCCL
   - RCCL
   - DeepEP
   - MSCCL (Microsoft Collective Communication Library — CUDA/NCCL custom-algorithm
     runtime; no non-CUDA backend, included as a communication baseline)

   **Keep all cloned files after the analysis is complete — do not delete them.**

2. **Mine the commit logs.** For each cloned project, inspect the commit history for commits related to non-CUDA hardware support and CUDA bug fixes. Read the diffs to look for evidence of:
   - CUDA features, e.g. CUDA graphs usage
   - Other hardware optimizations: Vulkan, AMX, ROCm, IPEX, SYCL, OpenCL
   - Unified memory usage: look for allocations via `cudaMallocHost`, `cudaMallocManaged`, `cudaMallocDevice`, `cudaMallocAsync`, `cudaMemAdvise`, and similar host/managed/unified-memory allocation and pinning calls, as well as any host-device memory mapping or migration logic built around them

   Record exact commit numbers (hashes), authors, and dates.

3. **Catalog kernels.** Create a list of kernels in `docs/kernels.md`, sorted by backend. Make a table to compare equivalent kernels across different backends. 

4. **Document findings.** Write findings in `docs/software/{PROJECT}.md` with one section per optimization, bug, hang, fix, or improvement. Flush this file after each analysis round. Make a sumary table at the top.

5. **Document authors.** Record authors, the projects they contributed to, their affiliations, languages used, and other relevant details. Save this in `docs/authors.md`.

6. **Build the findings database.** Create a searchable SQLite database at `findings.db` containing one row per finding. Required columns:

   - `project` — repository name
   - `file` — affected source file path (relative)
   - `commit_id` — full commit hash
   - `message` — commit message
   - `notes` — notes on the optimization
   - `backend` — target hardware backend (e.g. cuda, rocm, vulkan, opencl, sycl, amx, ipex)

   Populate it as analysis proceeds (one INSERT per finding) so it stays searchable alongside `docs/findings.md`.

7. **Resolve AI dependencies.** For each project, resolve its declared dependency tree (e.g., `pyproject.toml`, `setup.py`, `CMakeLists.txt`, `package.json`, `go.mod`, `conda`/`environment.yml`) and record the AI-related projects in it (e.g., PyTorch, CUDA toolkit, cuDNN, flash-attn, vLLM, Hugging Face packages). Save the per-project dependency resolution in `docs/dependencies.md`, one section per project, noting version constraints and which dependency is the source of each embedded AI kernel/library. Make a summary table.

8. **Draw the dependency graph.** Create an infographic that draws a dependency tree of the cloned projects, using the resolution from `docs/dependencies.md` to show how they relate to one another (e.g., which libraries embed which kernels, which frameworks depend on which backends, shared lineage such as SYCL TLA's CUTLASS fork). Save it as `docs/infographic.md` (with a rendered image, e.g. `docs/infographic.png`, generated via a tool such as Mermaid, or D3).

9. **Note key functions and call graphs.** Note key functions implementing device capability and functions that call into these. Try to use a static analysis tool to map out the call graph. Note the findings in docs/callgraph.md.

10. **Combined interactive html.** Combine all the findings md files in docs into a single interactive root-level `index.html`. Apply shared scaffolding in [REPORTING.md](../REPORTING.md). Ensure that tables can be sorted and filtered, infographics can be selected and mouseovers give helpful information. Make sure the html is fully self contained and embeds all js, images and other elements.

    The report must open with an **executive summary** as the first tab/section (before the findings table), containing all five of:

    - **Dependency and coverage infographic.** Near the top of the executive summary, embed the rendered infographic from `docs/infographic.png` — the project lineage/forks tree plus the project × backend coverage heatmap — with a caption explaining what the lineage edges and coverage cells mean. The full-size selectable views (combined PNG, lineage SVG, coverage table) must remain available in the Infographics tab.
    - **Quick start guide — how hardware backends are supported.** For every backend covered, explain the abstraction layer or API the projects use (e.g. HIP/ROCm, SYCL/oneAPI, Vulkan, OpenCL, Metal/MPS, DirectML, XLA/Pallas, CANN/ACLNN, Gaudi, Neuron, MUSA, WebGPU, AMX/SME), how kernels are dispatched to it, and the minimal build flags / runtime environment variables needed to enable it. Keep it actionable: a reader should be able to go from a clean checkout to a non-CUDA build.
    - **Steps needed to add a backend.** An ordered checklist derived from the code actually surveyed: (1) identify the device abstraction / dispatch layer; (2) implement capability queries (`supports_op`, device properties, availability probes); (3) port or bind a kernel for each family in the master table (start with GEMM, quantized matvec, attention, elementwise/norm); (4) wire memory management (unified / pinned / host-device / USM); (5) register the backend in build files, package metadata and runtime selection; (6) add correctness tests plus a CUDA/CPU reference fallback; (7) document remaining gaps in `docs/kernels.md`.
    - **Master table from `docs/kernels.md`.** Embed the kernel-family × backend master comparison — the same table that heads the Kernels tab — directly in the executive summary, with the columns and rows sortable/filterable where practical.
    - **SWOT analysis for each vendor.** One compact Strengths / Weaknesses / Opportunities / Threats block per hardware vendor covered (NVIDIA CUDA, AMD ROCm, Intel SYCL/oneAPI + AMX, Apple Metal/MPS, Microsoft DirectML, Google TPU/XLA, AWS Trainium/Neuron, Habana/Gaudi, Huawei Ascend/CANN, Moore Threads MUSA, Qualcomm Hexagon, Arm Ethos-U/SME, WebGPU, and CPU/SIMD). Ground every bullet in the findings database and kernel-coverage evidence, not generic marketing claims. **Sort the blocks by capability — kernel-family coverage first, then findings and project breadth — so the most capable alternatives appear first.**

    Generate the executive summary from `findings.db` and `docs/kernels.md` inside `helpers/make_findings_html.py` so it is rebuilt with the report and never hand-maintained as a second copy.

    Every tab must open with a visible top-level heading, and **every section heading in every tab** must carry its own `#` permalink to that section. Every tab and section must be deep-linkable by its anchor (`index.html#summary`, `#academy`, `#findings`, `#infographic`, `#kernels`, `#authors`, `#dependencies`, `#callgraph`, and each section's slug). Loading the page with any of those hashes, or clicking a heading's `#`, must open the tab that contains the target and scroll to it. Provide a global **section search box** on every tab that filters all section headings across all tabs, shows each match with its tab name, and opens plus scrolls to the selected section.

11. **Document backend coverage gaps.** For each hardware backend (CUDA as the reference), document where it is missing or weak on a kernel family — e.g. collectives/allreduce only exist for CUDA and Hexagon; optimizer step only for CUDA/Vulkan/SYCL; MoE / grouped GEMM absent from Metal/WebGPU/CPU/Hexagon/Ethos-U/zDNN; quantized matvec missing on CPU/Hexagon/Ethos-U/zDNN. For each gap, record how it might be filled: (a) **substitution** — reuse an existing kernel or vendor runtime for the same op (e.g. oneDNN / ACLNN / Gloo / MPI, a generic elementwise loop in the target backend's runtime); and (b) **AI-assisted authoring** — adapt a reference kernel (CUDA `mmvq.cu` → another ISA) or write a new kernel from scratch with an LLM given the op spec + reference implementation. Record this in docs/kernels.md under "Backend coverage gaps".

12. **Kernel academy (moved).** The Kernel Academy now lives in the crosscutting [`academy`](../academy/README.md) subproject (foundation basics first, then the Kernel Academy track: `../academy/sources/98-kernel-academy.md` + concept figures, generated by `../academy/helpers/make_kernel_academy.py`). This report links there instead of embedding a copy; start new readers at `../academy/` (Chapters 2, 3, 6).

13. **Backend snippet atlas.** Find real backend snippets involving **GEMM**, **attention**, and
    **RoPE** for **ROCm**, **CUDA**, **SYCL**, **Triton**, and **other backends** in cloned
    repositories, tests, examples, generated kernels, findings, and source history. Match equivalent
    implementations across backends where possible; don't invent snippets, source, results, or
    coverage; record `not checked`, `unverified`, `reported`, `verified`, `inferred`, `abridged`,
    `no snippet found`, and `no free full text found` accurately. Search current source + history;
    preserve checked revisions + accessed/checked dates; keep cloned files.

    **Write `snippets.md`.** One annotated section per snippet. Include a visible caption +
    section-based code-block / table numbering + artifact label; backend + kernel family + exact
    source project + URL + revision + version + relative file + symbol + line range + commit +
    author + license + original language + checked + not checked + source status + claim supported;
    shape + dtype + layout + strides + accumulation + numeric tolerance + tiling + vectorization +
    register + shared / local + global memory + synchronization + launch + dispatch + hardware +
    software + boundary + correctness + test + benchmark + performance + source-derived vs.
    inferred vs. unchecked + limitations. **Explain what every snippet computes + how it works**;
    add **block-by-block + line-by-line annotations** and minimal context; mark `abridged` or
    otherwise incomplete excerpts; don't reconstruct missing code or rely on in-code comments.
    Preserve code accurately + syntax-highlight + specify language. Family-specific requirements:
    **GEMM** — M/N/K + leading dimensions + transpose + A/B/C + epilogue + tensor-core / MFMA /
    DPAS / SYCL / Triton `tl.dot` + accumulation + tile + boundary; **attention** — batch + heads
    + sequence + head dimensions + Q/K/V + KV cache + causal + mask + scaling + softmax + online
    accumulation + prefill + decode + paged + grouped; **RoPE** — Q/K + rotary pairs + head
    dimensions + positions + inverse frequencies + scaling + interleaved + half-split + complex +
    partial-rotary + in-place + cache + dispatch. Include relevant `docs/kernels.md` +
    `docs/findings.md` + `docs/academy.md` + `tensorverify` + sibling cross-references without
    duplicating canonical content.

    **Additional kernel families + repo-specific examples to consider.** Beyond the required GEMM +
    attention + RoPE baseline, find source-backed snippets for:

    - **Quantized matvec + quantized GEMM:** FP8 / FP4 / INT8 / INT4 + other supported formats;
      block scaling; packing; dequantization + accumulation; matvec + matmul variants.
    - **Grouped / MoE GEMM:** ragged + expert dispatch; routing; `count_experts`; `topk-moe`;
      `moe-weighted-reduction`; expert combine + output reduction; grouped + quantized variants.
      Also check SSD/NVMe-resident expert streaming (expert weights streamed/prefetched from
      NVMe to GPU per routing decision, GPU-direct storage, expert caching) where source-present
      in serving stacks (vLLM/SGLang/DeepSpeed offload paths); otherwise record `not checked`.
      Serving-economics context: `agentic-ecosystem` memory tiers.
    - **Attention variants.** Separate source-present snippets for:
      - **Flash / prefill attention:** causal + non-causal; masks; chunked prefill; long context;
        online softmax.
      - **Decode attention:** single-token + short-query; **GQA / MQA**; KV reuse; split-K
        reduction; `flash_attn_combine`; MLA variants where present.
      - **Paged / KV-cache attention:** block tables; KV append + insertion; cache layout; quantized
        KV; paged prefill + decode; scatter + dispatch; `cache_kernels_fused` + equivalents.
      - **Multi-head latent attention (MLA):** compressed KV; query + key transforms; absorbed +
        non-absorbed forms; MLA cache + attention kernels.
      - **Sliding-window / local / sparse attention:** windows; sparse blocks; selected KV;
        attention sinks; masking + KV-pruning + indexing; `lightning-indexer`, `hisparse` +
        repo-specific sparse kernels.
    - **RMSNorm / LayerNorm:** per-row reductions; scale + bias + residual; in-place + out-of-place;
      `rms_norm`, `norm`, `RMS_NORM_MUL`, `RMS_NORM_MUL_ROPE`, **QK-norm**; fused + unfused.
    - **GeGLU / SiLU / GLU:** gated activations; projection + epilogue fusion; `fusion`, `glu`,
      `geglu`, `reglu`, `gglu`, `swiglu`, `fused_sigmoid_gate_mul`, `fused_pre_fc_norms`.
    - **Softmax:** numerically stable max + exponential + reduction + normalization; masked + scaled
      + causal + attention; `softmax`, `soft_max`, `softcap`, `fused_sigmoid`; fused softmax +
      top-k when source-present.
    - **Embedding / gather + scatter:** token embeddings; `get_rows`, `set_rows`, `getrows`,
      `set-rows`, `embedding`, `gather`, `scatter`, `add_id`, `add-id`, `k_index_select_cat`; KV
      insertion + cache scatter + layout + dispatch.
    - **Top-k / argsort + sampling:** `argmax`, `argsort`, `topk`, `top-k`, `top-k-mask`,
      `grouped_topk`, `topk-moe`, `topk_radix`; top-k + top-p; temperature + softmax sampling;
      repetition penalties + token selection; `triton_kernels/topk.py`, `triton_kernels/reduce.py`
      + other repo samplers; fused sampling.
    - **Linear attention / GDN / SSM / WKV / GLA:** recurrent + chunked scan; `gated_delta_net`,
      `gated-delta-net-mma`, `ssm`, `ssm-conv`, `ssm-scan`, `wkv`, `gla`, `dsv4-hc`, `mamba`,
      `Mamba/SSM`; recurrent-state + reset + cache + scan handling.
    - **State-space conv + scan:** `ssm-conv`, `ssm-scan`, `ssm_conv`, `ssm_scan`; convolution +
      scan stages; recurrent-state updates + reset + chunked + recurrent forms.
    - **Quantize / dequantize + cast + copy + layout:** `quantize`, `dequant`, `dequantize`,
      `quantize_q`, `fp8`, `fp4`, `cpy`, `contig_copy`, `copy`, `cvt`, `convert`, `repack`, `cast`,
      `transpose`, `roll`, `pad`, `fill`, `clamp`, `memcpy`, `batch-copy`; dtype conversion;
      packing + unpacking; strides + transposition + layout + address-space; accelerator USM + DMA
      + pinned + unified + device + host memory + mapping + migration when relevant.
    - **Elementwise + reductions + scans:** `add`, `mul`, `scale`, `acc`, `binbcast`, `binary`,
      `unary`, `elementwise`, `clamp`, `pad`, `fill`, `sum`, `mean`, `sumrows`, `sum_rows`,
      `argmax`, `cumsum`, `scan`, `associative_scan`, `triton associative scan`; broadcasting +
      scale + residual + sum + mean + reduction + scan; numeric-order + NaN + infinity + boundary
      checks.
    - **Collectives:** `allreduce`, `all_reduce`, `all-reduce`, `allgather`, `all_gather`,
      `all-gather`, `reduce_scatter`, `reduce-scatter`, `all_to_all`, `alltoall`, `all-to-all`,
      `broadcast`, `prims`, `msccl`, `oneCCL`, `RCCL`, `NCCL`, `HCCL`, `Gloo`, `MPI`, `UCC`,
      `NVSHMEM`, `rocSHMEM`, `DeepEP`, `MSCCL`, `XCCL`; backend + topology + message-size +
      latency + bandwidth + ordering + reduction-numeric + memory + synchronization + dispatch;
      check `docs/collectives.md` rather than duplicating it.
    - **Optimizer step:** Adam + AdamW + SGD + Lion + LAMB + other repo optimizers; `opt-step`,
      `adam`, `adamw`, `sgd`, `lion`, `lamb`, `quantizer`, `fused_adam`, `FusedAdam`, `FusedAdamW`,
      `FusedLion`, `FusedLamb`, `FusedSgd`, `fused_lamb`; verify source + don't infer fusion from
      names. Fused + unfused; distributed + sharded + offloaded + CPU + accelerator; state dtype +
      accumulation + clipping + weight decay + scheduling + scaling + checkpointing +
      reproducibility + correctness + numeric checks.
    - **Convolution + pooling + im2col:** Conv1D / Conv2D / Conv3D + transposed + depthwise +
      grouped + strided + padded + dilated convolution; pooling + adaptive pooling; `im2col` /
      `col2im`; CNN + diffusion + multimodal + non-LLM workloads; check actual source.
    - **Repo-specific long-tail scan:** inspect `docs/kernels.md`, `docs/findings.md`,
      `docs/academy.md`, `docs/drivers.md`, cloned repositories, generated + vendor kernels, tests
      + commit history. Include actual source-backed `fwht`, `snake`, `softcap`, `solve_tri`,
      `out-prod`, `roll`, `pad`, `upscale`, `fill`, `clamp`, `lightning-indexer`,
      `moe-weighted-reduction`, `count_experts`, `mul_mat_stream_k_fixup`, `dsv4-hc`, `gla`,
      `hisparse`, `batch-copy`, `get_rows_back`, `set_rows`, `add-id`, `tsembd`, `flash_attn`,
      `paged_attention`, `scan`, `topk`, `quantize`, `dequant`, `cpy`, `convert`, `norm`, `fusion`
      + every other source-present backend-specific kernel; mark aliases + duplicates + `abridged`
      + `unverified` + `not checked` + `no snippet found`; don't treat repo inventory as proof or
      invent snippets. Include `DRM_ACCEL` + `DRM_IOCTL_ACCEL`, accelerator-driver **registration
      + dispatch + memory + fence + synchronization + capability + queue + runtime + test**
      snippets as **driver** rather than tensor-kernel findings when relevant; canonical driver
      details remain in `docs/drivers.md`.

    **Compare across backends.** Build sortable / filterable **kernel-family × backend** coverage
    + per-snippet + **ROCm / CUDA / SYCL / Triton / other-backend** comparisons. Compare syntax +
    abstraction + launch + dispatch + build + runtime + layout + dtype + numeric + tile + memory
    + synchronization + tensor-core + hardware + version + generated + handwritten + correctness +
    testing + performance + availability + portability + limitations + canonical variant; compare
    like-for-like shapes + semantics + versions + hardware + tests; don't rank backends or infer
    speedups without measured + verified evidence. List unsupported + missing + not-checked gaps +
    possible source + test + vendor-primitive + AI-assisted adaptation + verification approaches;
    don't conflate `no snippet found`, `unverified`, `not checked`, and `no free full text found`.

    **Expose a `snippets` tab.** Register `snippets.md`, title **Snippets**, generated **Snippets**
    `#snippets`, render source + annotations + comparison + captions + syntax highlighting +
    permalinks + live search + deep links + `snippets.html`, and rebuild generated `index.html`
    with `helpers/make_findings_html.py`; keep output self-contained + responsive + accessible;
    apply [REPORTING.md](../REPORTING.md), shared model + `YYYY-MM-DD` attribution +
    **AI-generated — may have errors** + verification disclaimer + source + caption + numbering +
    accuracy + rendering checks; preserve stricter local requirements.

14. **Study fused kernels.** Find + document actual source-backed **fused-kernel** implementations
    + source-derived + inferred + unchecked evidence + equivalent unfused chains across **ROCm**,
    **CUDA**, **SYCL**, **Triton**, and other backends; check source + revision + path + symbol +
    version + author + license + hardware + tests + benchmarks + generated output + dispatch +
    commit history where available. Don't infer fusion from names + marketing; record `not checked`,
    `unverified`, `reported`, `verified`, `inferred`, `abridged`, `no snippet found`, and what
    couldn't be checked; don't invent results + speedups. Separate **fusion in source**, **compiler
    fusion**, **vendor-primitive fusion**, **graph fusion**, **persistent / megakernels**, and
    **claimed-only fusion**. Provide real snippets + annotations when available + source accuracy +
    plain-English explanation before code + syntax highlighting + caption + section numbering +
    provenance + testing + license + hardware + version + rendering checks.

    Candidate families to check, **not claims of coverage**: **GEMM + epilogue** (bias +
    activation + residual + scaling + reduction + output conversion + quantization + RoPE +
    layout); **QKV projection + RoPE + KV-cache append**; **fused attention**; **FlashAttention**
    (+ online softmax + scaling + mask + KV + output + epilogue); **RoPE + attention**; **norm +
    GEMM**; **activation + GEMM**; **GEMM + GEMM**; **fused MLP**; **grouped / MoE GEMM + routing
    + expert dispatch + combine**; **RoPE + QK-norm**; **KV-cache + attention**; **quantization +
    GEMM**; **fused optimizer**; **fused sampling**; prefill + decode; training + inference;
    dense + quantized + sparse + MoE; CPU + accelerator. Check actual coverage + mark unsupported
    + unfused + not-found + not-checked; don't assume every listed fusion exists.

    **Explain what fusion changes + why; don't assume fusion helps.** Identify original unfused
    operator chain + fused kernel + combined + removed + retained operations + intermediate
    tensors + memory reads + writes + allocations + launches + synchronization + layout conversions
    + passes. Distinguish reduced traffic + launch + allocation + intermediate storage + reuse +
    locality + hardware primitives + overhead + parallelism + numeric passes from added
    recomputation + registers + shared / local + scratch + spills + occupancy + serialization +
    synchronization + launch-configuration + backend restrictions + lost parallelism + when fusion
    hurts. Analyze memory-bound + compute-bound + arithmetic intensity + roofline + cache + HBM +
    SRAM + registers + vector + tensor-core + NPU / accelerator + CPU memory + tiling +
    workgroup + warp / wavefront + sizes + head dims + dtype + quantization + sequence + batch +
    hardware + backend + build + runtime + dispatch + graph capture + version. Check numeric
    reassociation + accumulation + order + precision + rounding + nondeterminism + mask + boundary
    + dropout + RNG + scaling + online softmax + RoPE + KV quantization + output tolerance +
    reproducibility + correctness + tests + generated + optimized output + independent
    reproduction + measured performance + conditions + source report vs. verified; check correctness
    against unfused reference + backend + hardware when possible; don't infer benchmark + shipping
    + adoption + hardware + independent verification from source. Compare candidate fused + unfused
    implementations across backends; recommend evidence-supported investigation + what would change
    assessment; note no-source + no-test + no-benchmark + no-hardware + no-full-text +
    no-reproduction + inaccessible-source status; **no invented output + no unmeasured performance
    claims**.

    **Output.** Add `snippets.md` section **Fused kernels** + Snippets-tab per-kernel mechanism +
    source + annotation + fused-vs-unfused + cross-backend + memory + launch + numeric +
    correctness + performance + dispatch + hardware + limits + recommendations + checked + not
    checked + what would change assessment + unchecked gaps. Reuse existing findings + canonical
    references in `docs/kernels.md`, `docs/findings.md`, `docs/academy.md`, `applications`,
    `tensorverify`, `agentic-ecosystem`, `llm`, `aihw`, `hwaccel`; don't duplicate canonical
    material. Apply shared scaffolding + rendering + verification requirements; don't create
    actual outputs as part of this task-list change unless separately requested.

15. **Broad per-project static analysis.** Run appropriate **static-analysis tools** over every
    cloned repository + source file + language + generated + vendor + test + example + driver +
    kernel + backend + build + config component where practical. Required source languages:
    **C**, **C++**, **Python**, **Rust**, and **every other language present**; don't limit scans
    to AI kernels. Check current source + tests + examples + generated code + repo history +
    build + package + driver + accelerator backends + CUDA + ROCm + SYCL + Triton + others when
    relevant. Use available tools + project configuration + pinned versions + safe scratch +
    sandbox + no network + read-only source scans where possible; don't invent tool runs + results
    + findings + fixes + coverage + clean bills; preserve cloned files + raw + normalized outputs
    + logs + SARIF + JSON + CSV + HTML when generated. Record checked + not checked + `not checked`
    + `unverified` + `reported` + `verified` + `inferred` + `abridged` + `no findings` + `no snippet found`
    + `no source`, `unavailable`, `not supported`, `failed`, `partial`, `timed out`,
    `skipped`, `generated`, `vendor`, `excluded`, `third-party`, `false positive`, `duplicate`,
    `fixed`, `unfixed`, `contested`, `untested`, `not reproducible`, `not reproducible in current environment`,
    source + test + build + runtime + hardware + verification blockers + accessed +
    checked + revision + version + accuracy + confidence + severity + evidence + limitations.
    Distinguish `no findings` from `not checked` + `partial` + `failed` + `unavailable` + `not supported`
    + `excluded` + `no source`; `no findings` only after checking coverage + logs +
    errors + skipped + excluded + generated + vendor + unchecked + unsupported + timed-out files.
    Redact secrets + sensitive values + credentials + tokens + private source + personal data from
    findings + raw output + logs + snippets + summaries + links; don't publish inaccessible /
    licensed / private material; preserve provenance + license + attribution + checked revision.

    **Suggested tools; use others + match actual language + project + repo + environment.** Check
    tool availability + version + configuration + build requirements + supported version + source
    format + plugin + compiler + backend + operating system + accelerator + evidence + license;
    don't assume installed tools. Use compilation + lint + type + test + security + correctness +
    memory + concurrency + undefined-behavior + portability + performance + style + complexity +
    dead-code + dependency + supply-chain + API + secret + injection + unsafe + formatting +
    documentation + generated-code + test-coverage analysis **when appropriate**; don't confuse
    static analysis + compiler checks + type checking + formatting + runtime testing + fuzzing +
    sanitizers + dynamic + hardware + verification; mark separately what actually ran.

    - **C:** `clang-tidy`, `clang-check`, **Clang Static Analyzer** + `scan-build`, `cppcheck`
      (C mode), `GCC -fanalyzer`, `Semgrep`, `CodeQL`, `CodeChecker`, `Infer`, `Sparse`, `Smatch`,
      `CBMC`, `KLEE`, `Frama-C`, `Flawfinder`, `Coverity`, `Universal Ctags` + call-graph tools
      when available; check `cmake`, `meson`, `ninja`, `make`, `autoconf`, `automake`, `build`
      + `compile_commands.json`, `compile_flags`, includes + defines + macros + generated headers +
      cross-compilers + hardware-specific toolchains + `DRM`, `CUDA`, `ROCm`, `SYCL`, `OpenCL`,
      `Metal`, `Vulkan`, `DirectML`, kernel + accelerator extensions + version + build flags.
    - **C++:** `clang-tidy`, `clang-check`, `clang++ -fsyntax-only`, `clang-format --check`,
      **Clang Static Analyzer** + `scan-build`, `cppcheck`, `GCC -fanalyzer`, `Semgrep`, `CodeQL`,
      `CodeChecker`, `Infer`, `include-what-you-use`, `cpplint`, `cmake-format`, `clangd`,
      `Coverity`, `Sonar`, `PVS-Studio`, `SYCL` + `dpcpp` + `icpx`, `clang++ -fsycl`, `hipcc`,
      `nvcc`, `ROCm`, `CUDA`, `CUTLASS`, `SYCL-TLA`, `Triton` bindings + vendor compiler checks;
      check `CMake`, `Bazel`, `Ninja`, `Meson`, `Conan`, `vcpkg`, `compile_commands.json`, `C++`
      standard + extensions + templates + generated code + cross-compilation + hardware + backend +
      dispatch + instruction + numeric + build + test configuration. Distinguish C++ + CUDA + HIP +
      SYCL + OpenCL + Metal + Vulkan + DirectML + MPI + accelerator extensions + language dialect.
    - **Python:** `Ruff`, `Pylint`, `flake8`, `pyflakes`, `pycodestyle`, `pydocstyle`, `Black` +
      `black --check`, `Ruff format`, `isort`, `mypy`, `pyright`, `pyre`, `pytype`, `pyre-check`,
      `Bandit`, `Semgrep`, `CodeQL`, `Sonar`, `vulture`, `Radon`, `Xenon`, `pylint`, `Safety`,
      `pip-audit`, `deptry`, `osv-scanner`, `detect-secrets`, `TruffleHog`, `hypothesis` type /
      property checks when separately run; check `pyproject.toml`, `setup.py`, `setup.cfg`,
      `requirements*.txt`, `Pipfile`, `poetry.lock`, `pdm.lock`, `uv.lock`, `conda`, `environment.yml`,
      `tox`, `nox`, `pytest`, `ruff`, `mypy`, `pyright`, `pre-commit`, `package`, `version`,
      `revision`, `generated`, `vendor`, `tests`, `notebooks`, `kernels`, `ROCm`, `CUDA`, `SYCL`,
      `Triton`, `NumPy`, `PyTorch`, `JAX`, `TensorFlow`, accelerator + hardware + backend + dispatch
      + type + numeric + correctness + test configuration; **don't treat `pytest`, `hypothesis`,
      fuzzing, sanitizers, `CBMC`, `Miri`, or `KLEE` as purely static when runtime + hardware are
      involved.**
    - **Rust:** `cargo check`, `rustc` diagnostics, `Clippy`, `cargo fmt --check`, `Rustfmt`,
      `cargo doc`, `Semgrep`, `CodeQL`, `cargo audit`, `cargo deny`, `cargo udeps`, `cargo machete`,
      `cargo vet`, `cargo geiger`, `cargo bloat`, `Miri`, `CBMC`, `KLEE`, `Sanitizers`
      + `ASAN` + `MSAN` + `TSAN` + `LSAN` + `UBSan`, `cargo fuzz`, `Loom`, `Shuttle`, `proptest`,
      `Kani`, `Creusot`, `Prusti`, `Verus`, `Flux` when available + separately classified;
      check `Cargo.toml`, `Cargo.lock`, workspace + features + target + toolchain + `RUSTFLAGS` +
      `Clippy.toml` + `rustfmt.toml` + `cargo-deny` + `cargo-audit` + generated + vendor +
      `unsafe` + FFI + `PyO3`, `maturin`, `cuda`, `HIP`, `ROCm`, `SYCL`, `Triton`, `GPU`, `NPU`
      + accelerator + backend + hardware + numeric + test + version + revision + dispatch + OS +
      cross-compilation + target architecture + correctness + performance + testing + verification.
      `cargo check`, `Clippy`, `rustc`, `Cargo`, `Miri`, `Kani`, `Creusot`, `Prusti`, `Verus` +
      `Flux` + `CBMC` + `KLEE` + sanitizers + `cargo fuzz` + `Loom` + `Shuttle` + `proptest` are
      **not claimed to run**; mark what actually ran + not run + runtime + formal + dynamic +
      verification distinction + unchecked.
    - **Other languages:** inventory `C#`, `C`, `C++`, `Python`, `Rust`, `Go`, `Java`, `JavaScript`,
      `TypeScript`, `Shell`, `Bash`, `Zsh`, `Fish`, `PowerShell`, `Batch`, `Perl`, `Ruby`, `PHP`,
      `Swift`, `Objective-C`, `Objective-C++`, `Kotlin`, `Scala`, `Clojure`, `Haskell`, `OCaml`,
      `F#`, `Erlang`, `Elixir`, `Lua`, `R`, `Julia`, `MATLAB`, `Fortran`, `Ada`, `Zig`, `Nim`,
      `Dart`, `Groovy`, `Verilog`, `SystemVerilog`, `VHDL`, `Chisel`, `Scala`, `SpinalHDL`, `Circt`,
      `MLIR`, `LLVM`, `PTX`, `SASS`, `SPIR-V`, `CUDA`, `HIP`, `ROCm`, `SYCL`, `OpenCL`, `Metal`,
      `Triton`, `GLSL`, `HLSL`, `WGSL`, `SQL`, `CMake`, `Make`, `Ninja`, `Meson`, `Bazel`, `Starlark`,
      `Dockerfile`, `Container`, `YAML`, `JSON`, `TOML`, `XML`, `HTML`, `CSS`, `Markdown`, `TeX`,
      `Protobuf`, `Thrift`, `GraphQL`, `Nix`, `Terraform`, `HCL`, `Ansible`, `RegExp`, generated +
      vendor + configuration + schema + build + test + documentation + notebooks + other source;
      select appropriate `clang-tidy`, `Semgrep`, `CodeQL`, `tree-sitter`, `ast`, `language server`,
      `compiler`, `linter`, `formatter`, `type checker`, `schema checker`, `dependency scanner`,
      `secret scanner`, `license scanner`, `ShellCheck`, `shfmt`, `PowerShell Script Analyzer`,
      `PSScriptAnalyzer`, `CheckMate`, `Perl::Critic`, `RuboCop`, `PHPStan`, `Psalm`,
      `PHPCS`, `SwiftLint`, `ktlint`, `detekt`, `SpotBugs`, `Error Prone`, `PMD`, `Checkstyle`,
      `go vet`, `staticcheck`, `golangci-lint`, `gosec`, `revive`, `errcheck`, `nilness`,
      `govulncheck`, `dotnet`, `Roslyn`, `StyleCop`, `SecurityCodeScan`, `ESLint`, `Biome`, `Oxlint`,
      `tsc`, `deno lint`, `node --check`, `Prettier`, `actionlint`, `zizmor`, `Hadolint`, `trivy`,
      `checkov`, `terraform`, `tflint`, `kubeconform`, `kube-score`, `yamllint`, `xmllint`,
      `tidy`, `html-validate`, `stylelint`, `sqlfluff`, `cppcheck`, `clang`, `cmake`, `make`,
      `ninja`, `Meson`, `CMake`, `CMakeLists`, `Doxygen`, `Sphinx`, `mdbook`, `Vale`, `proselint`
      + **all other available tools appropriate to actual source**; if no suitable tool exists,
      use repo-native checks + safe custom read-only scans + `not supported`, don't invent results.
      Cross-reference repo inventory + `docs/authors.md`, `docs/kernels.md`, `docs/drivers.md`,
      `docs/findings.md`, `docs/callgraph.md`, `docs/dependencies.md`, `docs/academy.md` + sibling
      projects; don't duplicate canonical content.

    **Per-project outputs.** Create `static-analysis/PROJECT/`, one folder per cloned project;
    `PROJECT` = sanitized repo folder. Record original project + resolved URL + pinned revision +
    version + checked date + generated + source + language + backend + build + test + source version
    + inventory. Keep cloned source separate + unmodified. Required per-project artifacts:
    `static-analysis/PROJECT/index.md`, generated `static-analysis/PROJECT/index.html`,
    `static-analysis/PROJECT/findings.md`, `static-analysis/PROJECT/findings.json`,
    `static-analysis/PROJECT/findings.csv`, `static-analysis/PROJECT/summary.json`,
    `static-analysis/PROJECT/checks.md`, `static-analysis/PROJECT/tools.md`,
    `static-analysis/PROJECT/languages.md`, `static-analysis/PROJECT/unscanned.md`,
    `static-analysis/PROJECT/raw/`, `static-analysis/PROJECT/logs/`,
    `static-analysis/PROJECT/sarif/`, `static-analysis/PROJECT/raw-output/`,
    `static-analysis/PROJECT/normalized/`, `static-analysis/PROJECT/artifacts/`. Keep original +
    raw + failed + partial + timed-out + empty + no-findings + unsupported + excluded + generated +
    vendor + duplicate + false-positive + verified + unverified + fixed + unfixed + skipped +
    unscanned outputs. Require per-project summary + complete findings index + source provenance +
    reproducible commands + versions + revisions + configuration + checked + not checked + failures
    + artifacts + source links + finding details + annotations + recommendations + verification +
    false-positive + duplicate + test + rendering checks + per-language + per-backend + per-tool +
    per-file + per-rule + per-severity + per-confidence + per-status + per-finding breakdowns.

    Render per-project + aggregate outputs self-contained + responsive + accessible + sortable +
    filterable + searchable + `#` + permalinks + live search + stable anchors + syntax-highlighted
    code + standalone plain-English explanation before code + captions + section numbering +
    evidence + source + artifact labels + disclaimer + model + `YYYY-MM-DD` + **AI-generated — may
    have mistakes** + verify claims; preserve shared + local requirements. Checks actually run:
    `git diff --check`; Python syntax checks; rendering checks; command exit codes; links; sources;
    captions; numbering; attribution; filters; search + permalinks + deep links + history + details
    + restoration; no hidden essential content; no external runtime assets; no secrets; no invented
    output; no checks claimed that weren't run. **Don't implement outputs as part of this task-list
    change unless separately requested.**

    **Aggregate `docs/static-analysis.md`.** Summarize every project + original + sanitized
    PROJECT + source + revision + version + language + backend + tool + version + command + config
    + generated + checked + status + findings + severity + confidence + evidence + source +
    verification + false-positive + duplicate + fix + test + artifact + checked + not checked +
    source-derived + inferred + unchecked + verified + unverified + reported + inaccessible +
    incomplete + timed-out + failed + no-findings + no-source + not-supported + excluded + skipped
    + unscanned + license + secrets-redacted + limitations + recommendations + what would change
    assessment + remaining gaps + cross-project + canonical references + aggregate counts +
    per-language + per-backend + per-tool + per-project + per-file + per-rule + per-severity +
    per-confidence + per-status + per-finding + historical + reproduction + verification +
    remediation + recommendations + cross-links to **`static-analysis/PROJECT/`**, `docs/kernels`,
    `docs/findings`, `docs/callgraph`, `docs/authors`, `docs/dependencies`, `docs/drivers`,
    `docs/academy`, `snippets`, `applications`, `tensorverify`, `agentic-ecosystem`, `llm`, `aihw`,
    `hwaccel`. Per finding record exact `file` + `relative_file` + `line` + `column` + `end_line` +
    `end_column` + `symbol` + `language` + `kind` + `backend` + `project` + `PROJECT` + `id` +
    `fingerprint` + `rule` + `rule_id` + `rule_name` + `tool` + `tool_version` + `command` +
    `category` + `subcategory` + `severity` + `confidence` + `priority` + `message` + `title` +
    `description` + `explanation` + `reasoning` + `evidence` + `source` + `source_url` + `commit`
    + `revision` + `version` + `source_line` + `snippet` + `context` + `trace` + `call_stack` +
    `data_flow` + `cwe` + `cve` + `owasp` + `license` + `author` + `checked_date` + `accessed` +
    `claim_supported` + `inferred` + `verified` + `unverified` + `not checked` + `source_status` +
    `false_positive` + `duplicate` + `duplicate_of` + `suppression` + `exclusion` + `generated` +
    `vendor` + `third_party` + `test` + `suggested_fix` + `patch` + `remediation` + `fix_status` +
    `fix_verified` + `test_added` + `test_result` + `regression` + `correctness` + `performance` +
    `security` + `safety` + `reliability` + `portability` + `numeric` + `hardware` + `software` +
    `backend` + `dispatch` + `version` + `reproduction` + `reproducer` + `what_would_change` +
    `uncertainty` + `limitations` + `not_checked` + `raw_output` + `artifact`. Snippets in
    findings must accurately preserve source + mark `abridged`, `reconstructed` + `unverified` +
    `not checked`, explain what code does + key behavior + annotation + source + evidence +
    recommendation + syntax + language + caption + numbering before code; don't invent line
    numbers + snippets + findings + results + sources + commits + tests + fixes + vulnerabilities.

    **Tab registration + rendering.** Register `docs/static-analysis.md`, title **Static analysis**
    + tab **`static-analysis`** + anchor `index.html#static-analysis`, render `docs/static-analysis.html`,
    add nav + tab id + heading + `#` + live-section-search + deep-link + scrolling + restoration +
    history + sort + filter + mouseover + click + focus + details + full reasoning + source +
    evidence + confidence + payload + annotations + artifacts + findings + per-project links + what
    checked + not checked + rendering + numbering + attribution + shared disclaimer + rendered
    output verification; rebuild generated root `index.html`, `docs/static-analysis.html`, per-project
    `index.html`, `snippets`, `docs/*.html`, mirrors + aggregate +
    per-project + findings + artifacts as supported by `helpers/make_findings_html.py` + shared
    `REPORTING`. Preserve all existing tabs + stricter local + shared requirements + formatting +
    output + generated + checked + repository + verification + no actual outputs unless separately
    requested.

16. **Trace the end-to-end accelerator dispatch path.** Follow one operator dispatch — at minimum
    **GEMM / matmul**, **attention**, and **convolution**; optionally softmax / norm / elementwise
    and a collective — from framework code through the math or kernel library, the runtime API,
    the driver ioctl and command submission, the host MMIO doorbell, device scheduling and
    execution, the completion write and interrupt, the driver ISR / bottom half, fence / event /
    stream synchronization, and back up through the runtime and library to the framework. Use
    **CUDA** (NVIDIA proprietary driver + `open-gpu-kernel-modules`) and **ROCm** (`amdgpu` +
    `amdkfd` + ROCR/HIP) as the reference paths; add Level Zero, Vulkan, Metal, DirectML or a
    `DRM_ACCEL` path only where a source-backed chain exists. Record `no source available`,
    `binary only`, `vendor-doc-only`, `inferred`, and `not checked` honestly instead of inventing
    a stage, register, packet field, or ioctl.

    **Additional repositories (clone into `git-repos` when absent; keep every clone).**
    `NVIDIA/open-gpu-kernel-modules` (kernel-mode driver; firmware/GSP and some HAL paths remain
    closed), `ROCm/ROCR-Runtime` (HSA runtime + `libhsakmt`), `ROCm/HIP` (`clr`),
    `ROCm/rocBLAS`, `ROCm/hipBLASLt`, `ROCm/composable_kernel`, `ROCm/MIOpen`,
    `intel/compute-runtime` (Level Zero), and the existing `linux` clone for
    `drivers/gpu/drm/amd/amdgpu` + `drivers/gpu/drm/amd/amdkfd` + `drivers/accel/*` +
    `dma-fence` + `sync_file` + `include/uapi/linux/*`. Pin and record revision, version, and
    access date.

    **Framework layer — where the operator enters.** For PyTorch record the `aten` operator
    (`aten::matmul`, `aten::mm`, `aten::bmm`, `aten::conv2d`,
    `aten::scaled_dot_product_attention`), its dispatch key and `at::native` implementation, the
    `torch.compile` / Inductor path (generated Triton or template kernel, `extern_kernels`), the
    stream (`at::cuda::getCurrentCUDAStream`), the cuBLAS / cuBLASLt handle and workspace, and the
    Python → C++ → CUDA/HIP boundary. For JAX record `jax.lax.dot_general` /
    `jax.nn.dot_product_attention` → HLO `dot` / `convolution` / `custom-call`, the XLA:GPU fusion
    and emitter, `StreamExecutor`, and any Triton or cuBLAS / cuDNN lowering. For TensorFlow
    record the `MatMul` / `Conv2D` op kernel → StreamExecutor → cuBLAS / cuDNN path. For serving
    and model code (vLLM, SGLang, Transformers, Diffusers) record the layer that calls the
    framework op and any custom kernel (FlashAttention, CUTLASS, Triton). Map the exact Python
    frame, C++ symbol, and launch site; don't infer the path from the framework name alone.

    **Library layer — the kernel that actually runs.** Record the selected library and entry point
    (cuBLAS/cuBLASLt `cublasGemmEx` / `cublasLtMatmul`, cuDNN frontend or legacy conv engine +
    plan, CUTLASS kernel, FlashAttention `mha_fwd` / `mha_bwd`, ROCm `hipblasLtMatmul` /
    `rocblas_gemm_ex`, MIOpen solver, Composable Kernel instance, Triton launcher), the heuristic
    or autotune that selected it, the kernel name as submitted, grid / block / shared-memory /
    register launch configuration, workspace and stream, and the shape / dtype / layout /
    transpose / epilogue parameters. Separate the generated-code path (`torch.compile`, XLA,
    Triton JIT) from the hand-written path.

    **Runtime and submission layer — enqueue to driver.** Record the runtime call that submits
    work (`cudaLaunchKernel`, `cudaLaunchKernelEx`, `cudaGraphLaunch`, `cudaMemcpyAsync`,
    `hipLaunchKernelGGL`, `hipModuleLaunchKernel`, `hipGraphLaunch`,
    `zeCommandListAppendLaunchKernel` + `zeCommandQueueExecuteCommandLists`), the stream/queue and
    allocation path (`cuMemAllocAsync`, `hipMallocAsync`, USM), and whether the work is eager,
    captured into a graph, or replaying a graph. Then record the driver boundary: device-node open
    (`/dev/nvidiactl`, `/dev/nvidia0`, `/dev/kfd`, `/dev/dri/renderD*`, `/dev/accel/*`), the ioctl
    name/number and argument structs where source exposes them, channel/queue creation,
    command-buffer or GPFIFO / AQL / PM4 packet construction, and the exact submit ioctl. Cite
    file, symbol, revision, and line range at every step; distinguish userspace runtime from
    kernel driver.

    **Doorbell, scheduling, execution, completion, interrupt, wake-up.** Explain how the host tells
    the device that new work exists: the `mmap`ed doorbell page/register, the value written, the
    write barrier/ordering around it, and how the command processor or compute front-end fetches
    and schedules it (GPFIFO/runlist on NVIDIA, AQL/MEC or PM4 on AMD). Then trace completion: the
    device's memory write (timestamp, semaphore, or fence value) with release ordering, the MSI-X
    interrupt (vector, top half, bottom half / threaded handler / workqueue), `dma_fence` /
    `sync_file` signalling, the wait-queue wake-up, and the ioctl/poll return that unblocks
    `cudaStreamSynchronize`, `cudaEventSynchronize`, `hipStreamSynchronize`, or an event wait.
    Cover the spin/no-interrupt path, the coalesced-interrupt path, and the error path (sticky
    error, `cudaGetLastError`, `CUDA_ERROR_LAUNCH_FAILED`, Xid, GPU reset, context loss). Mark
    firmware-owned and closed-source stages explicitly.

    **ISA-level cross-check (AMD/ROCm + NVIDIA PTX).** Decode the submitted kernel's code object with AMD's
    machine-readable GPU ISA XML specifications + the `IsaDecoder` API in the MIT-licensed
    [`GPUOpen-Tools/isa_spec_manager`](https://github.com/GPUOpen-Tools/isa_spec_manager)
    (<https://gpuopen.com/machine-readable-isa/>; XML for CDNA 1–5 and RDNA 1–4, schema docs,
    CMake ≥3.10 tools, `explorer::Spec` API) to connect the library kernel to the actual ISA
    instructions, encodings, operands, and data formats that reach the compute units. For
    NVIDIA, check the submitted PTX (and SASS where available) against the official PTX ISA
    documentation (<https://docs.nvidia.com/cuda/parallel-thread-execution/index.html>,
    PTX ISA 9.5), using instructionsets.com's PTX integer-arithmetic index
    (<https://instructionsets.com/ptx/categories/integer-arithmetic-instructions/>) and
    cross-ISA Bit-Field Extract compare
    (<https://instructionsets.com/compare/bit-field-extract/>) and the PTX-basics tutorial
    (<https://viswaravi.github.io/blog/cuda/microarchitecture/ptx-basics/>) only as secondary
    navigation / background — the official PTX ISA is canonical, and cross-vendor mappings
    there are semantic relationships, not guaranteed one-to-one translations. Record
    whether the decode/check was actually performed, on which code object / revision / target
    (`gfx*` for AMD, `sm_*` / PTX ISA version for NVIDIA), and use `tensorverify` / `aihw` as
    the canonical ISA-source lists instead of duplicating PDF/XML provenance here. Treat
    instruction scheduling and execution timing as hardware/firmware-owned
    unless a vendor document supports a claim; don't invent opcodes, encodings, or timings.

    **Per-operation chains + backend comparison.** Give one end-to-end chain each for GEMM/matmul,
    attention, and convolution, and note where the chain differs for elementwise / norm / softmax
    and for collectives (cross-reference `docs/collectives.md`; don't duplicate NCCL/RCCL). Build a
    stage × backend table (CUDA, ROCm, Level Zero, Vulkan, Metal, DirectML, DRM_ACCEL) naming the
    exact API, ioctl/packet/doorbell mechanism, completion and interrupt mechanism, and evidence
    status; leave missing or closed stages marked rather than filled in.

    **Latency/ordering model, not invented numbers.** Describe where each stage blocks or is
    asynchronous, what is stream-ordered versus host-synchronous, where memory visibility is
    established (release/acquire, `cudaStreamSynchronize`, event, fence), and how graph
    capture/replay changes submission overhead. Do not present measured latency or throughput
    unless actually measured in this environment with the method recorded; otherwise use
    `not measured` plus a conceptual ordering only.

    **Output `docs/dispatch.md` + `docs/dispatch.html` + Dispatch-path tab.** One section per layer
    and per operation, a summary table at the top, section-numbered figures / tables / code blocks,
    a plain-English explanation before every code sample, and annotated source excerpts with
    project, file, symbol, revision, line range, URL, license, access date, and `source-backed` /
    `vendor-doc-backed` / `inferred` / `not checked` status. Add an interactive swimlane/sequence
    infographic (framework → library → runtime → driver → hardware → completion → interrupt →
    wake-up → return) with hover/click details, per-operation and per-backend toggles, and source
    links; it must be a real diagram, not cards. Register `docs/dispatch.md` as the **Dispatch
    path** tab (`#dispatch`) in `helpers/make_findings_html.py`, render the HTML mirror, and
    rebuild `index.html`; preserve self-contained output, permalinks, deep links, live and section
    search, keyboard access, attribution, and the AI-generated disclaimer. Cross-link
    `docs/drivers.md`, `docs/callgraph.md`, `docs/snippets.md`, `docs/kernels.md`,
    `docs/collectives.md`, `tensorverify`, `aihw`, `agentic-ecosystem`, and `llm`; don't duplicate
    canonical device-node, kernel-family, or correctness content. Record per-stage findings in
    `findings.db` (`backend` = `cuda` / `rocm` / `linux` / `level-zero` / …, `notes` = layer + API
    + direction) and keep the DB as the source of truth. Don't implement the outputs as part of
    this task-list change unless separately requested.

## Notes

- Apply shared checkpointing, review, and subagent limits in [REPORTING.md](../REPORTING.md).
- Context limits may be a constraint. If so, work in chunks of 64k or 32k.
- Use one subagent per repository to speed up processing, still running at most 3 subagents
  at a time. Database concurrency is OK as SQLite is the engine resolving multiple updates.
- Use relative file paths when referencing documentation (`docs/kernels.md`, `docs/findings.md`, `docs/authors.md`, `docs/dependencies.md`).
- `findings.db` is a first-class output alongside `docs/` — keep it and do not delete it after the analysis.

## Static analysis of device-capability call graphs (step 9)

`docs/callgraph.md` is produced by `helpers/make_callgraph.py`. No `ctags`, `cscope` or `clang` binary is
available in this environment, so the analyzer uses two **static** front-ends that need only
Python's standard library and `git`:

1. **Python (`ast`).** For each tracked `*.py` file in `vllm`, `sglang`, `pytorch`, `triton`,
   `jax`, `transformers`, `diffusers` and `deepspeed`, keep files mentioning a capability keyword
   (`device_capab`, `device_propert`, `is_*_available`, `supports_op`, `capabilit`, `amx`, `sm90`,
   `gfx9`, …), skipping `test/tests/ci/.ci/examples/benchmarks/scripts/docs/tools`. Parse with
   `ast.parse`; index every `FunctionDef`/`AsyncFunctionDef` whose name matches a **specific
   entry-point whitelist** (`get_device_capability`, `get_device_properties`, `get_device_name`,
   `get_device_count`, `get_current_device`, `is_pin_memory_available`, `is_fully_connected`,
   `is_integrated_gpu`, `get_device_communicator_cls`, `supports_op`, `device_supports_op`,
   `supports_buft`, `backend_init`, `device_init`, `get_device_capabilities`,
   `_init_amx_conv_state`, `amx_process_weight_after_loading`). Generic names such as
   `is_available` are deliberately excluded — they produced noisy edges from test helpers.
   Then walk the tree with a stack of enclosing definitions; each `ast.Call` becomes an edge
   `enclosing_function -> callee`, with caller and callee recorded as `file:line`.
2. **C/C++ (`git grep` index + regex).** For `llama-cpp`, `pytorch`, `directml`, `sycl-compiler`,
   `nccl` and `rccl`, use `git grep -n -E` over selected source directories (`ggml/src`,
   `aten/src/ATen/native/{cuda,hip,mps,vulkan}`, `DxDispatch/src`, `sycl/source`,
   `unified-runtime/source`, `src`, …) for capability APIs (`ggml_backend_dev_supports_op`,
   `ggml_backend_supports_buft`, `ggml_backend_dev_init`, `urDeviceGetInfo`,
   `cudaDeviceGetAttribute`, `hipDeviceGetAttribute`, `at::cuda::getCurrentCUDAStream`,
   `CompileGraph`, `D3D12GetInterface`, …). The first matching definition line and the remaining
   matching lines are emitted as definition / caller sites with `file:line`.

Edges are **grouped by method name**: several backends define the same capability method on
different classes (vLLM's `Platform` subclasses, PyTorch's device interfaces), so an edge means
"calls a method with this name", not proven dynamic dispatch to one class. Macro-generated C++
definitions and aliases can be missed. Both front-ends are approximations — virtual/dynamic
calls are not resolved. Every `file:line` in `docs/callgraph.md` comes from the checked-out
source; nothing there is hand-written.

The following command runs the static analyzer, which writes `docs/callgraph.md`; it uses Python
syntax trees for Python repositories and Git-grep indexing plus regular expressions for C/C++
repositories.

```bash
python3 helpers/make_callgraph.py    # writes docs/callgraph.md (AST for Python, git-grep index for C/C++)
```

Current result: 8 Python repos, 6 C/C++ repos, 103 Python capability functions / 7,687 caller
edges and 10 C/C++ APIs / 44 caller sites. A Mermaid graph of the most-connected entry points and
the capability-dispatch tables are in `docs/callgraph.md`.

## findings.db Schema

`findings.db` is a SQLite database and is the **source of truth** for all
findings. `docs/findings.md` is a rendered, human-readable view generated
from it (one Markdown section per row). One row = one finding: an
optimization, bug, hang, fix, or improvement discovered while mining a
repository's commit history.

### Table `findings`

| Column     | Type   | Description |
|------------|--------|-------------|
| `id`       | INTEGER| Primary key, autoincrement. Stable identifier per finding. |
| `project`  | TEXT   | Repository name (the folder under `git-repos/`, e.g. `pytorch`, `sycl-tla`, `llama-cpp`). |
| `file`     | TEXT   | Relative path of the affected source file (best-effort: first changed source file in the commit). |
| `commit_id`| TEXT   | Full 40-hex commit SHA of the finding. |
| `message`  | TEXT   | Original commit message / subject line. |
| `notes`    | TEXT   | Analyst notes: what the optimization / bug / hang / fix does and why it matters for non-CUDA or CUDA behavior. |
| `author`   | TEXT   | Commit author name (`%an`) — recorded per finding, as required by step 2. |
| `date`     | TEXT   | Commit author date, ISO `YYYY-MM-DD` (`%aI` truncated). |
| `backend`  | TEXT   | Target hardware backend. Values observed: `cuda`, `rocm`, `sycl`, `xpu`, `oneapi`, `ipex`, `amx`, `vulkan`, `opencl`, `metal`, `webgpu`, `dml`, `cpu`, `triton`, `tpu`, `npu`, `hpu`, `neuron`, `musa`, `mlu`, `onnx`, `openvino`. |

### Indexes

- `idx_project` on `findings(project)`
- `idx_backend` on `findings(backend)`
- `idx_commit` on `findings(commit_id)`
- `idx_file` on `findings(file)`

`helpers/emit_findings.py` maintains the DB from per-repository JSON in `docs/.findings/`
(`[project, short-hash, notes, backend]` rows): it resolves each hash with
`git show -s --format=%H|%ad|%an|%s`, records the first changed source file (falling back to the
first-parent diff for PR merge commits), then re-renders `docs/findings.md` from the table.

### Example queries

The following SQL snippet contains separate read-only queries against `findings.db`: list SYCL
findings, find findings whose message or notes mention graphs, count findings per author, count
findings per hardware backend, and find findings related to unified or pinned memory.

```sql
-- All SYCL findings (most relevant to non-CUDA)
select project, commit_id, message, file
  from findings
  where backend = 'sycl'
  order by id;

-- Graph / CUDA-graph work across repos
select project, commit_id, message
  from findings
  where message like '%graph%' or notes like '%graph%';

-- Findings by author, with affiliation-relevant e-mail
  select author, count(*) from findings group by author order by count(*) desc;

-- Per-backend counts
select backend, count(*)
  from findings
  group by backend
  order by count(*) desc;

-- Unified / memory-related work
select project, commit_id, message, notes
  from findings
  where notes like '%unified%' or notes like '%USM%' or notes like '%pinned%';
```

### Relationship to `docs/findings.md`

- `findings.db` is the source of truth; `docs/findings.md` is regenerated from
  it (one `##` section per row, in `id` order) after each analysis round.
- Findings are added as one `INSERT` per finding (via `helpers/emit_findings.py`),
  then the Markdown is re-rendered so the two stay in sync.

## Outputs (this analysis)

| Output | Contents |
|---|---|
| `findings.db` | SQLite, 711 findings (one row per optimization / bug / hang / fix / improvement) with `project`, `file`, `commit_id` (full SHA), `message`, `notes`, `backend`, `author`, `date`. Source of truth. |
| `docs/findings.md` | The same 711 findings rendered as one Markdown section each, regenerated from the DB by `helpers/emit_findings.py --render`. |
| `docs/software/{PROJECT}.md` | 32 per-project finding files (software findings), each with a summary table at the top, generated by `helpers/emit_findings.py --render-project`. |
| `docs/callgraph.md` | Device-capability functions and their callers from static analysis (`helpers/make_callgraph.py`), plus Mermaid call graphs. |
| `docs/kernels.md` | Kernel catalog sorted by backend (CUDA, ROCm/HIP, SYCL/oneAPI, Vulkan, OpenCL, Metal/MPS, DirectML, Triton, CPU/AMX/SIMD, TPU, NPU, HPU, Neuron, MUSA, WebGPU, Hexagon/Ethos-U/zDNN, collectives) plus cross-backend comparisons of equivalent kernels. |
| `docs/collectives.md` | Collective-communication analysis: common collectives and cost model, training/inference usage, MoE and DeepSeek/DeepEP dispatch-combine, providers (NCCL, RCCL, MSCCL, oneCCL/XCCL, HCCL, Gloo, MPI, UCC, NVSHMEM/rocSHMEM), framework mapping, survey evidence and a backend portability matrix. |
| `docs/authors.md` | Authors of the recorded findings, their projects, inferred affiliations (from commit e-mail domains), languages per project, and notable individuals. |
| `docs/dependencies.md` | Per-project AI dependency resolution (manifests, version constraints, which dependency supplies the embedded kernels). |
| `docs/infographic.md` + `docs/infographic.png` | Dependency tree (lineage/forks, Graphviz + Mermaid source) plus a project × backend coverage heatmap, rendered to PNG; sources in `docs/.infographic/`. |
| `docs/academy.md` + `docs/academy/*.svg` | Undergraduate kernel academy, generated by `helpers/make_academy.py`: one section per master-table family with a concept diagram, simple Python reference code, why it matters, substitutes, and compute/memory-bound plus hardware notes. |
| `index.html` | Fully self-contained interactive combined report. Opens with an executive summary (an interactive **framework → library → Linux driver → accelerator hardware** chain infographic — vertical stack with hover details and links to the mentioned projects/libraries — then the dependency/coverage infographic, the backend quick-start guide, steps to add a backend, the kernels master table, and a capability-ranked per-vendor SWOT analysis), followed by the sortable/filterable findings table, selectable infographics, and document tabs including Kernels, Collectives, Drivers, the illustrated Academy (second tab, syntax-highlighted code), Authors, Dependencies and Call graph, every section heading carrying a `#` permalink and deep-linkable via its anchor, every figure, code block, table, and infographic numbered according to section, a global section search box, plus a global AI-generated warning fixed at the bottom-right; hover details throughout; all CSS/JS/images embedded. |
| `git-repos/` | All 32 cloned repositories, kept after analysis (see `git-repos/README.md` for the requested-name → resolved-URL map). |
| `docs/*.html` + `docs/software/*.html` | Rendered **HTML mirror copies** of every Markdown report (e.g. `docs/kernels.md` ↔ `docs/kernels.html`, `docs/software/pytorch.md` ↔ `docs/software/pytorch.html`), using the **same CSS style as `index.html`** and with figures, code blocks, tables, and infographics numbered according to section. Generated by `helpers/make_findings_html.py`; the Markdown files remain the source of truth. |

Reproduce / extend the outputs. The following Bash commands insert findings, regenerate Markdown
and per-project views, rebuild authors/dependencies/call-graph/kernel/academy/HTML outputs, and
regenerate one infographic panel; run only the commands whose inputs are present.

```bash
python3 helpers/emit_findings.py docs/.findings/<repo>.json   # insert one repo's findings, then re-render
python3 helpers/emit_findings.py --render                     # regenerate docs/findings.md from findings.db
python3 helpers/fix_files.py                                  # re-point rows whose file is docs/build glue
python3 helpers/make_authors.py                               # regenerate docs/authors.md from findings.db
python3 helpers/emit_findings.py --render-project             # regenerate docs/software/<PROJECT>.md (32 files)
python3 helpers/make_deps_summary.py                          # regenerate the summary table in docs/dependencies.md
python3 helpers/make_callgraph.py                             # regenerate docs/callgraph.md (static call graph)
python3 helpers/make_academy.py                               # regenerate docs/academy.md + docs/academy/*.svg figures
python3 helpers/make_findings_html.py                         # regenerate the self-contained index.html
python3 docs/.infographic/make_panel_b.py             # regenerate the Panel-B coverage table (HTML)
```

`helpers/emit_findings.py` resolves short hashes to full SHAs via `git show -s`, skips commits that are
already in the table (dedupe guard), and treats PR merge commits' first-parent diff as the file
list. `docs/.findings/*.json` are the per-repository inputs, one file per repo.

HTML mirrors: every Markdown report (`docs/*.md`, `docs/software/*.md`) is also rendered to a
sibling HTML file by `helpers/make_findings_html.py` (e.g. `docs/kernels.md` → `docs/kernels.html`).
The combined `index.html` links to these HTML mirrors rather than to raw `.md` files, because raw
Markdown does not render properly as HTML in the browser. The `.md` files stay the source of truth.
Mirrors are rendered with the same stylesheet as the combined `index.html`. Every figure, code
block, table, and infographic carries section-based numbering according to the section in which
it appears; standalone mirrors retain section-local numbering within each file.

Coverage summary (recomputed from `findings.db`, 2026-12-13): 33 projects · 29 backends · 425 distinct commit authors · 2020-01-09 → 2026-12-10 · 711 rows, of which 213 carry the `cuda` backend and 498 non-CUDA backends. Counting keyword hits in `message` + `notes` (categories overlap, so they do not sum to the row count):

| Mining category (README step 2) | Findings |
|---|--:|
| Non-CUDA backends — Vulkan, AMX, ROCm/HIP, IPEX, SYCL, OpenCL, Metal, XPU/oneAPI, DML, NPU, TPU, HPU, Neuron, MUSA, WebGPU, Hexagon, zDNN, OpenVINO, Composable Kernel, oneDNN, Level Zero | 386 |
| CUDA graphs / PDL (capture, replay, graph trees, breakable & piecewise graphs) | 49 |
| `cudaMalloc*` / VMM / stream-ordered allocation (`cudaMallocAsync`, `MemPool`, `cuMem*`, `hipMemImportFromShareableHandle`, Level Zero `ext_memmap`) | 19 |
| Pinned / unified / host–device memory (`pin_memory`, USM, DMA-BUF, cache-coherent UMA, host-memory registration/offload) | 45 |
| Hangs, deadlocks, races, use-after-free, OOB, overflows | 61 |
| Performance improvements / regressions | 81 |

Reproduce those counts. The following Python snippet reads each finding’s message and notes,
combines them into one searchable string per finding, applies a set of regular-expression
categories, prints how many findings match each category, and notes that categories can overlap.

```bash
python3 - <<'EOF'
import sqlite3, re
rows=[(m or '')+' '+(n or '') for m,n in sqlite3.connect('findings.db').execute('select message,notes from findings')]
pats={
 'non-CUDA backends': r'rocm|\bhip\b|vulkan|\bamx\b|ipex|sycl|opencl|metal|\bmps\b|xpu|oneapi|directml|\bdml\b|\bnpu\b|\btpu\b|gaudi|hpu|neuron|musa|webgpu|triton|onednn|composable kernel|level zero|hexagon|zdnn|ethos|openvino',
 'cuda graphs/PDL': r'cuda graph|cudagraph|graph captur|graph replay|graph instantiate|graph tree|programmatic dependent|piecewise|breakable',
 'cudaMalloc*/VMM': r'cudaMalloc|MallocAsync|MallocManaged|MemAdvise|cuMem|VMM|ext_memmap|hipMemImport|MemPool|virtual memory',
 'pinned/unified/host-device': r'pin_memory|pinned|unified|USM|managed|dma.?buf|host memory|UMA|memmap|registered host|cache-coherent',
 'hangs/races/OOB': r'hang|deadlock|race|use-after|out-of-bounds|\bOOB\b|overflow',
 'perf': r'perf|throughput|latency|faster|speed|optimi[sz]|regression'}
for k,p in pats.items(): print(k, sum(1 for t in rows if re.search(p,t,re.I)))
EOF
```

40 findings sit at the intersection of a non-CUDA backend **and** a graph/memory API — the
clearest evidence of CUDA mechanisms being ported to other hardware.

## Steering — user directives (append-only)

- 2026-12-14 (user): Vendor SWOT analysis: **fix overlapping text** (table-layout:fixed dense
  cells; verify with a rendered probe at narrow+wide viewports, not source-only).
- 2026-12-14 (done): Sidebar-layout overlap of reader controls — fixed by offsetting `.ra-controls`
  in tab-native sidebar mode (reader_controls.py `layout_tabs_to_sidebar`).
