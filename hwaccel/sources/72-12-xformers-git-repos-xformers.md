# 12. xFormers — `git-repos/xformers` [#](#12-xformers--git-reposxformers)
- **Manifests:** `pyproject.toml`, `setup.py`, `requirements.txt`.- **AI deps:** `torch >= 2.10` ★ (build-system requirement), `numpy`,
`mslk` (from the `meta-pytorch/MSLK` kernel library, also vendored by PyTorch).

- **Backend deps:** CUDA and ROCm builds (`XFORMERS_BUILD_TYPE`, CUDA version detection); attention dispatch selects `cutlass`, `flash`, `triton`, or `small_k` backends.- **Kernel source:** ★ `xformers/csrc/attention/` and `xformers/csrc/swiglu/` hand-written + CUTLASS-based CUDA kernels; ★ Triton kernels under `xformers/ops/`.
<hr>
