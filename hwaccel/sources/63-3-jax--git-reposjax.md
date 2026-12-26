# 3. JAX — `git-repos/jax` [#](#3-jax--git-reposjax)
- **Manifests:** `pyproject.toml`, `setup.py`.- **AI deps:**- `jaxlib >= min, <= jax_version` ★ (XLA runtime — source of compiled kernels)- `ml_dtypes>=0.7.0`, `numpy>=2.2`, `opt_einsum`- **Backend extras:**- `[tpu]`: `libtpu`, `requests`- `[cuda]`: `jax-cuda12-plugin[with-cuda]`; `[cuda12]` / `[cuda13]`: `jax-cuda12-plugin` /
`jax-cuda13-plugin` (+ `-pyexe` variants), each pinned to the same `jaxlib` version

- `[cpu]`: no extras (CPU needs nothing beyond `jaxlib`)- **Kernel source:** ★ `jaxlib` bundles **XLA** (GPU/TPU/CPU backends) and **Pallas/Triton** lowering (`jax/_src/pallas/`, `jax/experimental/pallas/`). No kernels are in the Python `jax` package itself.
<hr>
