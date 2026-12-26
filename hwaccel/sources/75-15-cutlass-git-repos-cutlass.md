# 15. CUTLASS — `git-repos/cutlass` [#](#15-cutlass--git-reposcutlass)
- **Manifests:** `pyproject.toml`, `CMakeLists.txt`.- **AI deps:** `cuda-python>=11.8.0` ★, `numpy`, `scipy`; CUDA Toolkit ≥ 11.x; C++17.- **Backend deps:** NVIDIA CUDA (SM70–SM100); `CUTLASS_LIBRARY_IGNORE_KERNELS`/`CUTLASS_LIBRARY_EXCLUDE_KERNELS` control the built kernel set.- **Kernel source:** ★ header-only C++ templates in `include/cutlass/` and `include/cute/` — the canonical GEMM/conv/attention building blocks reused by PyTorch, xFormers, FlashAttention, vLLM, SGLang, and forked by SYCL-TLA.
<hr>
