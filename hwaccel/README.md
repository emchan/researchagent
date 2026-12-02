# Non-CUDA Hardware Optimization: AI Repository Analysis

## Task

Analyze AI repositories to better understand how AI software projects are optimized for non-CUDA hardware.

## Recipe

1. **Clone repositories.** Pull the following AI software repositories into a folder called `git-repos`.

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

   ### Communication
   - NCCL
   - RCCL
   - DeepEP

   **Keep all cloned files after the analysis is complete — do not delete them.**

2. **Mine the commit logs.** For each cloned project, inspect the commit history for commits related to non-CUDA hardware support and CUDA bug fixes. Read the diffs to look for evidence of:
   - CUDA features, e.g. CUDA graphs usage
   - Other hardware optimizations: Vulkan, AMX, ROCm, IPEX, SYCL, OpenCL
   - Unified memory usage: look for allocations via `cudaMallocHost`, `cudaMallocManaged`, `cudaMallocDevice`, `cudaMallocAsync`, `cudaMemAdvise`, and similar host/managed/unified-memory allocation and pinning calls, as well as any host-device memory mapping or migration logic built around them

   Record exact commit numbers (hashes), authors, and dates.

3. **Catalog kernels.** Create a list of kernels in `docs/kernels.md`, sorted by backend. Make a table to compare equivalent kernels across different backends. 

4. **Document findings.** Write findings in `docs/findings-{PROJECT}.md` with one section per optimization, bug, hang, fix, or improvement. Flush this file after each analysis round. Make a sumary table at the top.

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

10. **Combined interactive html.** Combine all the findings md files in docs into a single interactive docs/findings.html. Ensure that tables can be sorted and filtered, infographics can be selected and mouseovers give helpful information. Make sure the html is fully self contained and embeds all js, images and other elements.

## Notes

- Context limits may be a constraint. If so, work in chunks of 64k or 32k.
- Use one subagent per repository to speed up processing. Database concurrency is OK as SQLite is the engine resolving multiple updates.
- Use relative file paths when referencing documentation (`docs/kernels.md`, `docs/findings.md`, `docs/authors.md`, `docs/dependencies.md`).
- `findings.db` is a first-class output alongside `docs/` — keep it and do not delete it after the analysis.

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

`emit_findings.py` maintains the DB from per-repository JSON in `docs/.findings/`
(`[project, short-hash, notes, backend]` rows): it resolves each hash with
`git show -s --format=%H|%ad|%an|%s`, records the first changed source file (falling back to the
first-parent diff for PR merge commits), then re-renders `docs/findings.md` from the table.

### Example queries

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
- Findings are added as one `INSERT` per finding (via `emit_findings.py`),
  then the Markdown is re-rendered so the two stay in sync.

## Outputs (this analysis)

| Output | Contents |
|---|---|
| `findings.db` | SQLite, 492 findings (one row per optimization / bug / hang / fix / improvement) with `project`, `file`, `commit_id` (full SHA), `message`, `notes`, `backend`, `author`, `date`. Source of truth. |
| `docs/findings.md` | The same 492 findings rendered as one Markdown section each, regenerated from the DB by `emit_findings.py --render`. |
| `docs/kernels.md` | Kernel catalog sorted by backend (CUDA, ROCm/HIP, SYCL/oneAPI, Vulkan, OpenCL, Metal/MPS, DirectML, Triton, CPU/AMX/SIMD, TPU, NPU, HPU, Neuron, MUSA, WebGPU, Hexagon/Ethos-U/zDNN, collectives) plus cross-backend comparisons of equivalent kernels. |
| `docs/authors.md` | Authors of the recorded findings, their projects, inferred affiliations (from commit e-mail domains), languages per project, and notable individuals. |
| `docs/dependencies.md` | Per-project AI dependency resolution (manifests, version constraints, which dependency supplies the embedded kernels). |
| `docs/infographic.md` + `docs/infographic.png` | Mermaid dependency tree (lineage/forks) plus a project × backend coverage heatmap, rendered to PNG; sources in `docs/.infographic/`. |
| `git-repos/` | All 25 cloned repositories, kept after analysis (see `git-repos/README.md` for the requested-name → resolved-URL map). |

Reproduce / extend the outputs:

```bash
python3 emit_findings.py docs/.findings/<repo>.json   # insert one repo's findings, then re-render
python3 emit_findings.py --render                     # regenerate docs/findings.md from findings.db
python3 fix_files.py                                  # re-point rows whose file is docs/build glue
python3 make_authors.py                               # regenerate docs/authors.md from findings.db
python3 docs/.infographic/make_panel_b.py             # regenerate the Panel-B coverage table (HTML)
```

`emit_findings.py` resolves short hashes to full SHAs via `git show -s`, skips commits that are
already in the table (dedupe guard), and treats PR merge commits' first-parent diff as the file
list. `docs/.findings/*.json` are the per-repository inputs, one file per repo.

Coverage summary (recomputed from `findings.db`): 25 projects · 22 backends · 314 distinct
commit authors · 246 commit dates spanning 2020-01-09 → 2026-12-01 · 492 rows, of which 310 target
non-CUDA backends and 182 are CUDA-backend findings. Counting keywords in `message` + `notes`:

| Mining category (README step 2) | Findings |
|---|--:|
| Non-CUDA backends — Vulkan, AMX, ROCm/HIP, IPEX, SYCL, OpenCL, Metal, XPU/oneAPI, DML, NPU, TPU, HPU, Neuron, MUSA, WebGPU, Hexagon, zDNN, OpenVINO, Composable Kernel, oneDNN, Level Zero | 234 |
| CUDA graphs / PDL (capture, replay, graph trees, breakable & piecewise graphs) | 43 |
| `cudaMalloc*` / VMM / stream-ordered allocation (`cudaMallocAsync`, `MemPool`, `cuMem*`, `hipMemImportFromShareableHandle`, Level Zero `ext_memmap`) | 17 |
| Pinned / unified / host–device memory (`pin_memory`, USM, DMA-BUF, cache-coherent UMA, host-memory registration/offload) | 38 |
| Hangs, deadlocks, races, use-after-free, OOB, overflows | 44 |
| Performance improvements / regressions | 59 |

22 findings sit at the intersection of a non-CUDA backend **and** a graph/memory API — the
clearest evidence of CUDA mechanisms being ported to other hardware.
