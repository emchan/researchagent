# 25. DeepGEMM — `git-repos/deep-gemm` [#](#25-deepgemm--git-reposdeep-gemm)
- **Manifests:** `setup.py`, `CMakeLists.txt`, `csrc/`, `deep_gemm/include/`,
`third-party/cutlass` (git submodule).

- **AI deps:** `torch` ★ (required at build time for version/arch detection), CUDA Toolkit (nvcc,
per-SM arch flags from `torch.version.cuda`), ★ `third-party/cutlass/include/{cute,cutlass}` — the setup.py adds CUTLASS include dirs to every extension, so DeepGEMM is a CUTLASS-dependent kernel library.

- **Backend deps:** NVIDIA only — SM90 (Hopper WGMMA) and SM100/SM10x (Blackwell `tcgen05`,
TMEM, TMA multicast, 2-CTA clusters). `tilelang` appears in one experimental test, not as a build dep.

- **Kernel source:** ★ `deep_gemm/include/deep_gemm/impls/` (19 `.cuh`: `sm90_bf16_gemm`,
`sm100_fp8_fp4_gemm_1d1d`, `sm100_fp8_fp4_mega_moe_inference`, `sm100_mega_mhc_inference`, `sm100_mqa_logits`, `sm100_sparse_mqa_logits`, `sm100_tf32_hc_prenorm_gemm`, …) plus `csrc/jit_kernels/` — compiled just-in-time at import (DeepJIT), which is why CUTLASS is needed as headers rather than a linked library.
