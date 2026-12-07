# Non-CUDA Hardware Optimization: AI Repository Analysis

## Task

Analyze AI repositories to better understand how AI software projects are optimized for non-CUDA hardware.

The scope now runs one layer further down: how AI frameworks are accelerated with hardware through
libraries (NCCL, RCCL, oneCCL, DeepEP, DeepGEMM, ROCm, oneDNN, XLA, Triton) down to the device drivers
and accelerator hardware (NVIDIA, AMD, Intel, Qualcomm, Arm Ethos-U, Habana, Rockchip, Moore Threads).
The Linux kernel's Compute Acceleration Framework (`DRM_ACCEL`) and its AI accelerator drivers
(AMD AI Engine XDNA, Intel NPU, Arm Ethos-U, Qualcomm Cloud AI, Rocket, HabanaLabs) are catalogued in
`docs/drivers.md` and section 24 of the Academy.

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

12. **Kernel academy.** Create `docs/academy.md`, an undergraduate-level guide to every kernel family in the master table. Each section must explain what the kernel computes; include an infographic that illustrates the concept graphically; show a short reference implementation in simple Python (readable, not tuned, and syntax-highlighted in the report); add notes on why the kernel matters; list alternative kernels or vendor primitives that can substitute for it; and explain whether it is compute-bound or memory-bound and why that matters for the hardware. Generate the document and its figures with `helpers/make_academy.py`, and expose the same content as a sectioned **Academy** tab in `index.html` (generated by `helpers/make_findings_html.py`) so the guide is browsable directly in the report. Make Academy the **second tab**, immediately after the executive summary, and apply shared disclaimer scaffolding; keep a floating **AI-generated — may have errors** warning fixed at the bottom-right of every tab/page, not only the Academy tab.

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
| `findings.db` | SQLite, 686 findings (one row per optimization / bug / hang / fix / improvement) with `project`, `file`, `commit_id` (full SHA), `message`, `notes`, `backend`, `author`, `date`. Source of truth. |
| `docs/findings.md` | The same 686 findings rendered as one Markdown section each, regenerated from the DB by `helpers/emit_findings.py --render`. |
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

Coverage summary (recomputed from `findings.db`): 32 projects · 22 backends · 422 distinct commit authors · 2020-01-09 → 2026-12-01 · 686 rows, of which 206 concern CUDA features/bugs and 480 concern non-CUDA backends. Counting keyword hits in `message` + `notes` (categories overlap, so they do not sum to the row count):

| Mining category (README step 2) | Findings |
|---|--:|
| Non-CUDA backends — Vulkan, AMX, ROCm/HIP, IPEX, SYCL, OpenCL, Metal, XPU/oneAPI, DML, NPU, TPU, HPU, Neuron, MUSA, WebGPU, Hexagon, zDNN, OpenVINO, Composable Kernel, oneDNN, Level Zero | 353 |
| CUDA graphs / PDL (capture, replay, graph trees, breakable & piecewise graphs) | 47 |
| `cudaMalloc*` / VMM / stream-ordered allocation (`cudaMallocAsync`, `MemPool`, `cuMem*`, `hipMemImportFromShareableHandle`, Level Zero `ext_memmap`) | 17 |
| Pinned / unified / host–device memory (`pin_memory`, USM, DMA-BUF, cache-coherent UMA, host-memory registration/offload) | 43 |
| Hangs, deadlocks, races, use-after-free, OOB, overflows | 53 |
| Performance improvements / regressions | 66 |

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
