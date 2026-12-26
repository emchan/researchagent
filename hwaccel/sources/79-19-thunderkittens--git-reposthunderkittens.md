# 19. ThunderKittens — `git-repos/thunderkittens` [#](#19-thunderkittens--git-reposthunderkittens)
- **Manifests:** none at the root (header-only C++/CUDA); per-kernel makefiles in `kernels/`
(`kernels/common.mk`, where `NVCC := nvcc` sets the arch flags) and `tests/Makefile`.

- **AI deps:** CUDA Toolkit ★; C++20; CUTLASS headers (optional).- **Kernel source:** ★ `include/tk/` tile primitives (TMA, TMEM, warp specialization, MMA) and `kernels/` attention/GEMM kernels for Hopper/Blackwell.
<hr>
