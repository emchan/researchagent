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
   - ONNX Runtime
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

3. **Catalog kernels.** Create a list of kernels in `docs/kernels.md`, sorted by backend. Compare equivalent kernels across different backends.

4. **Document findings.** Write findings in `docs/findings.md` with one section per optimization, bug, hang, fix, or improvement. Flush this file after each analysis round.

5. **Document authors.** Record authors, the projects they contributed to, their affiliations, languages used, and other relevant details. Save this in `docs/authors.md`.

6. **Build the findings database.** Create a searchable SQLite database at `findings.db` containing one row per finding. Required columns:

   - `project` — repository name
   - `file` — affected source file path (relative)
   - `commit_id` — full commit hash
   - `message` — commit message
   - `notes` — notes on the optimization
   - `backend` — target hardware backend (e.g. cuda, rocm, vulkan, opencl, sycl, amx, ipex)

   Populate it as analysis proceeds (one INSERT per finding) so it stays searchable alongside `docs/findings.md`.

7. **Resolve AI dependencies.** For each project, resolve its declared dependency tree (e.g., `pyproject.toml`, `setup.py`, `CMakeLists.txt`, `package.json`, `go.mod`, `conda`/`environment.yml`) and record the AI-related projects in it (e.g., PyTorch, CUDA toolkit, cuDNN, flash-attn, vLLM, Hugging Face packages). Save the per-project dependency resolution in `docs/dependencies.md`, one section per project, noting version constraints and which dependency is the source of each embedded AI kernel/library.

8. **Draw the dependency graph.** Create an infographic that draws a dependency tree of the cloned projects, using the resolution from `docs/dependencies.md` to show how they relate to one another (e.g., which libraries embed which kernels, which frameworks depend on which backends, shared lineage such as SYCL TLA's CUTLASS fork). Save it as `docs/infographic.md` (with a rendered image, e.g. `docs/infographic.png`, generated via a tool such as Graphviz, Mermaid, or D3).

## Notes

- Context limits may be a constraint. If so, work in chunks of 64k or 32k.
- Use relative file paths when referencing documentation (`docs/kernels.md`, `docs/findings.md`, `docs/authors.md`, `docs/dependencies.md`).
- `findings.db` is a first-class output alongside `docs/` — keep it and do not delete it after the analysis.
