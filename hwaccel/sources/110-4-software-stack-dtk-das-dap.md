# 4. Software stack: DTK / DAS / DAP [#](#4-software-stack-dtk--das--dap)
- **DTK (DCU Toolkit)**: HIP + hipcc, MIOpen, rocBLAS/hipBLASLt, RCCL, rocFFT, rocPRIM,
hipCUB, rocthrust; OpenMP 4.5 full (5.0–5.2 partial), partial OpenACC, OpenCL; DTK runtime compatible with **ROCm 7.2 and CUDA 12.9** (DTK 26.10). DTK installs at `/opt/dtk` vs ROCm's `/opt/rocm` — mixing community ROCm images onto Hygon servers is the most common failure mode.

- **DAS**: AI software stack (adapted PyTorch/vLLM/Triton wheels tagged `+dtk…`/`+das…`,
2000+ operators, 100+ AI tools); DAS 2.0 (2026-12-15) tuned full inference chain for DeepSeek/GLM-class models; **OpenDAS** open extension suite (Ollama, LLaMA-Factory, vLLM DCU branches); **DAP**: AI platform / token-operations layer.

- Framework reality: `torch.cuda.*` maps to DCU transparently, but wheels must match
DTK/Python/OS triples exactly; `pip install torch` from PyPI silently breaks device detection/ABI. BF16 support was incomplete in early DTK (FP16 recommended for inference); MIOpen cache clears fix anomalous operator results; `LD_LIBRARY_PATH` misconfig causes most runtime errors.

- Migration cost framing (CSDN field report): CUDA→hipify→DTK ≈ 15 person-days vs
Ascend ≈ 60, Cambricon ≈ 30 for a mid-size project — Hygon is the lowest-friction domestic path for existing CUDA code.
