# 13. SageAttention — `git-repos/sageattention` [#](#13-sageattention--git-repossageattention)
- **Manifests:** `pyproject.toml`, `setup.py`.- **AI deps:** `torch` ★ (build-time via `torch.utils.cpp_extension.CUDAExtension`, `CUDA_HOME`,
and `torch._C._GLIBCXX_USE_CXX11_ABI`), `triton` ★ for the Triton kernels under `sageattention/triton/`; `SAGEATTN_SKIP_CUDA_BUILD` disables the CUDA extension build.

- **Backend deps:** NVIDIA CUDA (SM80/SM89/SM90/SM120); optional Triton path; Windows build support.- **Kernel source:** ★ `csrc/` quantized attention kernels (`qattn`, INT8/FP8/FP4) compiled via `CUDAExtension`.
<hr>
