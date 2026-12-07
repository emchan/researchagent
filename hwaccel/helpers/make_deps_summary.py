#!/usr/bin/env python3
"""Refresh the summary table at the top of docs/dependencies.md (README step 7).

The table is generated from findings.db (backend coverage per project) plus a curated
one-line description of each project's principal AI dependency / embedded kernel source,
which is documented in full in the per-project sections below it.
"""
import collections
import os
import re
import sqlite3

BASE = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
DB = os.path.join(BASE, "findings.db")
DOC = os.path.join(BASE, "docs", "dependencies.md")

# project -> (declared AI dependency / source of its embedded kernels, note)
INFO = {
    "pytorch": ("CUTLASS, FlashAttention, Composable Kernel, AITER, NCCL, oneDNN, XNNPACK, cuDNN", "vendored submodules + `third_party/xpu.txt` pin"),
    "tensorflow": ("XLA (vendored `third_party/xla`), cuDNN/cuBLAS, oneCCL, Triton codegen", "TFLite Vulkan/OpenCL/Metal delegates"),
    "jax": ("jaxlib → XLA, libtpu, jax-cuda12/13-plugin, ml_dtypes", "Pallas/Mosaic kernels live in jaxlib"),
    "deepspeed": ("torch, Triton, transformers, accelerate; per-accelerator op builders", "CPU Adam + NPU/HPU/XPU builder kernels"),
    "vllm": ("torch, FlashInfer, CUTLASS DSL, AITER, Marlin, tpu-inference, vllm-xpu-kernels", "per-backend `requirements/*.txt`"),
    "sglang": ("torch, flashinfer, sglang-kernel / sgl-kernel, DeepEP/DeepGEMM, TileLang, NVSHMEM", "AMD work via `3rdparty/amd` + AITER"),
    "tgi": ("transformers, tokenizers, kernels hub, bitsandbytes, flashinfer; Rust router", "Gaudi/Neuron/ROCm/XPU backend crates"),
    "llama-cpp": ("torch (CPU tooling), transformers, sentencepiece; ggml is self-contained", "19 `ggml-*` backends, no external kernel dep"),
    "directml": ("microsoft.ai.directml 1.9.1 (NuGet), DirectMLX.h, gpgmm, pybind11", "metacommand kernels shipped in DirectML.dll"),
    "transformers": ("torch, accelerate, tokenizers, safetensors, kernels-community", "flash-attn kernels resolved from the Hub"),
    "diffusers": ("transformers, torch, accelerate, peft, torchsde, onnx, safetensors", "attention processors delegate to SDPA/flash-attn"),
    "xformers": ("torch >= 2.10, `mslk`, CUTLASS submodule", "CUTLASS + `triton_splitk` attention kernels"),
    "sageattention": ("torch + CUDAExtension, Triton kernels", "SM80/SM89/SM90 quantized attention"),
    "flash-attention": ("torch, CUDA Toolkit; submodules CUTLASS + composable_kernel + AITER", "FA2 CUDA / FA3 Hopper / FA4 CuTe / ROCm CK+Triton"),
    "cutlass": ("cuda-python >= 11.8, CUDA Toolkit, NumPy, SciPy", "header-only CuTe/CUTLASS templates"),
    "sycl-tla": ("SYCL/oneAPI DPC++, NumPy, SciPy; CUTLASS fork", "CuTe/Xe kernels for PVC, BMG, CRI"),
    "triton": ("LLVM/MLIR, nanobind, cmake, ninja", "NVIDIA + AMD backends in `third_party/`"),
    "cuda-tile": ("CUDA Toolkit, LLVM external project", "CUDA Tile IR dialect + CAPI/Python bindings"),
    "deep-gemm": ("torch, CUDA Toolkit, CUTLASS + DeepJIT submodules", "SM90/SM100 FP8/FP4 grouped GEMM kernels"),
    "thunderkittens": ("CUDA Toolkit (C++20 header-only)", "tile primitives for Hopper/Blackwell/Rubin"),
    "megakernels": ("transformers==4.48.3, accelerate, pybind11, ThunderKittens submodule", "persistent megakernel demos"),
    "sycl-compiler": ("LLVM/MLIR, oneAPI SYCL runtime, Level Zero, IGC", "compiler generates kernels + AMX/JM lowering"),
    "nccl": ("CUDA Toolkit, IB/RoCE plugins, NCCL4PY bindings", "LL/LL128/simple/symmetric device kernels"),
    "rccl": ("ROCm, amd_smi/rocm_smi, rocSHMEM, mscclpp submodules", "NCCL fork with GDA alltoall + MSCCL kernels"),
    "deep-ep": ("torch, NVSHMEM, NCCL, CUDA Toolkit, DeepJIT submodule", "NVLink/IBGDA dispatch-combine kernels"),
    "msccl": ("NCCL (base runtime), CUDA Toolkit; optional NPKit and GDRCopy", "XML/MSCCLang custom collective algorithms interpreted on NCCL primitives"),
    "linux": ("Linux kernel DRM/DMA-BUF/MDL frameworks, GPU driver ABI", "DRM_ACCEL AI accelerator drivers, DRM compute, DMA-BUF shared memory"),
}


def main():
    c = sqlite3.connect(DB)
    backends = collections.defaultdict(collections.Counter)
    for p, b in c.execute("select project, backend from findings"):
        backends[p][b] += 1
    rows = []
    for proj in sorted(INFO, key=lambda p: -sum(backends[p].values())):
        deps, source = INFO[proj]
        be = ", ".join(f"{b}×{n}" for b, n in backends[proj].most_common(4))
        rows.append(f"| {proj} | {deps} | {source} | {be} |")
    table = (
        "## Summary table\n\n"
        "| Project | Principal AI dependencies (declared) | Source of embedded AI kernels/library | Backend evidence in `findings.db` |\n"
        "|---|---|---|---|\n" + "\n".join(rows) + "\n\n"
        + f"{len(rows)} projects; full per-project resolution follows. "
        "Counts are findings per backend from [`findings.db`](../findings.db).\n\n---\n\n"
    )
    doc = open(DOC).read()
    marker = "\n## 1. TensorFlow"
    if "## Summary table" in doc:
        doc = re.sub(r"## Summary table.*?\n---\n\n", table, doc, count=1, flags=re.S)
    else:
        i = doc.index(marker)
        doc = doc[:i] + "\n" + table + doc[i + 1:]
    open(DOC, "w").write(doc)
    print(f"refreshed dependency summary table: {len(rows)} projects")


if __name__ == "__main__":
    main()
