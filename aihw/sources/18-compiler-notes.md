# Compiler & toolchain support notes (GCC / LLVM / Clang)
What GCC and LLVM/Clang actually provide per backend; the hardware rows above link
here per vendor. Checked 2026-12-14.

<a id="compiler-nvidia"></a>
## NVIDIA (CUDA / PTX)

- clang compiles CUDA directly (`clang -x cuda`, NVVM/PTX middle end); nvcc
remains the reference driver compiler and uses the host GCC/Clang for host code.
Sources: [Clang docs](https://clang.llvm.org/docs/index.html),
[nvcc docs](https://docs.nvidia.com/cuda/cuda-compiler-driver-nvcc/index.html).
- LLVM IR / NVVM is the shared middle end for both nvcc and the clang CUDA path.
Source: [LLVM LangRef](https://llvm.org/docs/LangRef.html).

<a id="compiler-amd"></a>
## AMD (ROCm / HIP)
- hipcc wraps clang/LLVM to target CDNA/RDNA GPUs; the HIP runtime ships with ROCm.
Source: [ROCm docs](https://rocm.docs.amd.com/).
<a id="compiler-intel"></a>
## Intel (SYCL / oneAPI)
- DPC++/SYCL is compiled by icx (clang-based) or the dpcpp compiler; LLVM provides
the Intel GPU target path. Source:
[Intel oneAPI DPC++ docs](https://www.intel.com/content/www/us/en/developer/tools/oneapi/dpcpp-compiler.html).
<a id="compiler-apple"></a>
## Apple (Metal)
- Metal Shading Language is compiled by Apple's clang-based toolchain (the
`metal` driver); Metal performance shaders do not go through GCC. Source:
[MSL spec](https://developer.apple.com/metal/Metal-Shading-Language-Specification.pdf).
<a id="compiler-google"></a>
## Google (TPU)
- TPU compilation is via XLA (not a GCC/LLVM GPU-style backend); XLA lowers to TPU
instructions. Source: [XLA docs](https://www.tensorflow.org/xla).
<a id="compiler-others"></a>
## GCC's general role
- GCC has no native GPU backend; its role is host compilation (nvcc/hipcc host code,
driver and runtime builds). Source: [GCC manual](https://gcc.gnu.org/onlinedocs/gcc/).
