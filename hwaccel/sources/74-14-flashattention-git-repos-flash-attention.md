# 14. FlashAttention — `git-repos/flash-attention` [#](#14-flashattention--git-reposflash-attention)
- **Manifests:** `setup.py` (there is no `pyproject.toml` at HEAD — the build is driven entirely
by `setup.py`, which resolves wheels from GitHub releases unless `FLASH_ATTENTION_FORCE_BUILD`).

- **AI deps:** `torch` ★, `triton` ★ (Hopper/AMD path); build uses `CUDAExtension`/`CUDA_HOME` and `ROCM_HOME` + `IS_HIP_EXTENSION`.- **Backend deps:**- `BUILD_TARGET=cuda` (default) — SM80/SM90/SM100 kernels.- `BUILD_TARGET=rocm` — `ROCM_BACKEND` chooses `triton` or `ck` (**Composable Kernel**) (**non-CUDA**).- **Kernel source:** ★ `csrc/flash_attn/` CUDA kernels; ★ `hopper/` (FA3) and Blackwell (FA4) kernels; ★ ROCm path uses Triton or CK kernels from `csrc/composable_kernel/`.
<hr>
