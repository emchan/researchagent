<a id="refs"></a>
# References

Primary sources studied (the README’s related-work links), followed by instruction-set
references and supporting academic citations. Bracketed numbers in the text refer to this list.

  - Qiang, W., Yang, G., Rong, Y., & Gu, R. (2026). <b>TensorLean: Formal Verification of Production GPU Kernels.</b> arXiv:2612.05654. [https://arxiv.org/html/2612.05654v1](https://arxiv.org/html/2612.05654v1) · [PDF](https://arxiv.org/pdf/2612.05654)
  - MLC-AI. <b>TxVerify: Formal Verification of Compiled Production GPU Kernels in Lean.</b> [https://github.com/mlc-ai/tx-verify](https://github.com/mlc-ai/tx-verify)
  - Pasham, N. (2026). <b>Provably Safe and Fast GPU Kernels in Rust</b> (cuda-oxide <span class="mono">#[verify]</span> / Lean 4 compile-time proofs). [https://nihalpasham.github.io/posts/provably-safe-gpu-kernels/](https://nihalpasham.github.io/posts/provably-safe-gpu-kernels/)
  - gpu-verifier. <b>SentryWard: Automatic formal verification for warp-specialized GPU kernels.</b> [https://github.com/gpu-verifier/sentryward](https://github.com/gpu-verifier/sentryward)
  - Robertboy18. <b>MojoProof: Machine-checked proofs for compiled Mojo GPU kernels, in Lean.</b> [https://github.com/Robertboy18/MojoProof](https://github.com/Robertboy18/MojoProof)
  - Lu, J., Liu, Z., Wan, Y., Huang, Y., Wang, H., Yang, Z., Tang, J., & Guo, Z. (2024). <b>Process-Driven Autoformalization in Lean 4</b> (FormL4). arXiv:2406.01940. [https://arxiv.org/html/2406.01940v1](https://arxiv.org/html/2406.01940v1) · [PDF](https://arxiv.org/pdf/2406.01940)
  - Yang, B., Yuan, Y., Li, C., Wang, Z., Li, L., Zhang, B., Li, Z., & Wen, Z. (2026). <b>Construction–Verification: A Benchmark for Formalizing Applied Mathematics in Lean 4</b> (AMBER). arXiv:2602.01291. [https://arxiv.org/html/2602.01291v1](https://arxiv.org/html/2602.01291v1) · [PDF](https://arxiv.org/pdf/2602.01291)
  - lean-dojo. <b>Lean4Code: a VSCodium-based Lean-native code editor.</b> [https://github.com/lean-dojo/lean4code](https://github.com/lean-dojo/lean4code)

<a id="instruction-set-references-from-the-readme"></a>
## Instruction-set references (from the README)

  - AMD. <b>AMD Instinct CDNA5 Instruction Set Architecture.</b> [CDNA 5 ISA (PDF)](https://www.amd.com/content/dam/amd/en/documents/instinct-tech-docs/instruction-set-architectures/amd-instinct-cdna5-instruction-set-architecture.pdf)
  - AMD. <b>AMD Instinct MI300 (CDNA3) Instruction Set Architecture.</b> [MI300X / CDNA 3 ISA (PDF)](https://www.amd.com/content/dam/amd/en/documents/instinct-tech-docs/instruction-set-architectures/amd-instinct-mi300-cdna3-instruction-set-architecture.pdf)
  - Intel. <b>Intel® Architecture Instruction Set Extensions Programming Reference</b> (AMX; ID 790021). [Intel AMX reference](https://www.intel.com/content/www/us/en/content-details/790021/intel-architecture-instruction-set-extensions-programming-reference.html)
  - Arm. <b>Arm Scalable Matrix Extension (SME) Overview: SME and SME2.</b> [Arm documentation 109246](https://support.arm.com/documentation/109246/0101/SME-Overview/SME-and-SME2)
  - Intel. <b>Intel Graphics Compiler — vISA instruction set.</b> [vISA 6_instructions.md](https://github.com/intel/intel-graphics-compiler/blob/master/documentation/visa/6_instructions.md)
  - AWS. <b>Trainium/Inferentia2 Architecture Guide for NKI.</b> [AWS Neuron documentation](https://awsdocs-neuron.readthedocs-hosted.com/en/latest/nki/guides/architecture/trainium_inferentia2_arch.html)

<a id="supporting-academic-and-vendor-references"></a>
## Supporting academic and vendor references

  - Lustig, D., Sahasrabuddhe, S., & Giroux, O. (2019). A Formal Analysis of the NVIDIA PTX Memory Consistency Model. In <i>ASPLOS ’19</i>. Cited in TensorLean as the basis for its PTX weak-memory model.
  - Lamport, L. (1978). Time, clocks, and the ordering of events in a distributed system. <i>Communications of the ACM</i>, 21(7). The happens-before relation underlying the symbolic graphs.
  - Gu, R., et al. (2016). CertiKOS: An Extensible Architecture for Building Certified Concurrent OS Kernels. In <i>OSDI ’16</i>. Source of the push/pull concurrency discipline.
  - Gu, R., et al. (2018). Certified Concurrent Abstraction Layers. In <i>PLDI ’18</i>. Rely–guarantee composition used by TensorLean’s Theorem 4.
  - IEEE (2019). <i>IEEE Standard for Floating-Point Arithmetic</i>, IEEE Std 754-2019. Basis of the round-off/tolerance analysis.
  - de Moura, L., & Ullrich, S. (2021). The Lean 4 Theorem Prover and Programming Language. In <i>CADE 28</i>. The proof assistant underlying all five systems.
  - de Moura, L., & Bjørner, N. (2008). Z3: An Efficient SMT Solver. In <i>TACAS</i>.
  - Barbosa, H., et al. (2022). cvc5: A Versatile and Industrial-Strength SMT Solver. In <i>TACAS</i>.
  - NVIDIA (2026). <i>Parallel Thread Execution ISA, Version 9.5.</i> [PTX ISA](https://docs.nvidia.com/cuda/parallel-thread-execution/)
  - NVIDIA (2026). <i>CUDA Programming Guide.</i> [docs](https://docs.nvidia.com/cuda/cuda-programming-guide/)
  - Dao, T. (2024). FlashAttention-2: Faster Attention with Better Parallelism and Work Partitioning. In <i>ICLR</i>. See also Dao et al., FlashAttention, <i>NeurIPS</i> 2022; and FlashAttention-3/-4.
  - DeepSeek-AI (2025–2026). DeepSeek-V3, DeepSeek-V3.2, and DeepSeek-V4 technical reports ([arXiv:2412.19437](https://arxiv.org/abs/2412.19437) · [PDF](https://arxiv.org/pdf/2412.19437), [arXiv:2512.02556](https://arxiv.org/abs/2512.02556) · [PDF](https://arxiv.org/pdf/2512.02556), [arXiv:2606.19348](https://arxiv.org/abs/2606.19348) · [PDF](https://arxiv.org/pdf/2606.19348)). Source of the DeepGEMM kernels evaluated.
  - Hsu, P.-L., et al. (2025). Liger-Kernel: Efficient Triton Kernels for LLM Training. In <i>ICML 2025 CODEML Workshop</i>.
  - Paszke, A., et al. (2019). PyTorch: An Imperative Style, High-Performance Deep Learning Library. In <i>NeurIPS</i>. Source of the <span class="mono">allclose(rtol,atol)</span> tolerance semantics.
  - Kwon, W., et al. (2023). Efficient Memory Management for Large Language Model Serving with PagedAttention (vLLM). In <i>SOSP ’23</i>.
  - Betts, A., et al. (2012). GPUVerify: a verifier for GPU kernels. In <i>OOPSLA</i>. Baseline in TensorLean’s comparison.
  - Driscoll, B., et al. (2026). Equivalence Checking of ML GPU Kernels (Volta). In <i>OOPSLA</i>.
  - He, M., et al. (2026). M2K: Making the Model-Kernel Interface Explicit for Reliable CUDA Kernel Verification. In <i>SOSP</i>.
  - Liew, D., Cogumbreiro, T., & Lange, J. (2024). Sound and Partially-Complete Static Analysis of Data-Races in GPU Programs (FaialAA). In <i>OOPSLA</i>.
  - Li, G., & Gopalakrishnan, G. (2010). Scalable SMT-based verification of GPU kernel functions (PUG). In <i>FSE</i>.
  - Higham, N. J. (2002). <i>Accuracy and Stability of Numerical Algorithms</i>, 2nd ed. SIAM. Basis of the unit-roundoff bounds.
  - Moore, R. E., Kearfott, R. B., & Cloud, M. J. (2009). <i>Introduction to Interval Analysis</i>. SIAM. Used for real-value range inference.
  - Anthropic (2025). A postmortem of three recent issues. Cited for silent kernel-bug impact on frontier training.
  - OpenAI (2024). Unexpected responses from ChatGPT (status incident). Cited for silent-corruption impact.
  - NVIDIA (2026). Compute Sanitizer documentation. Dynamic baseline in the bug-finding comparison.
  - Martínez, G., et al. (2026). Kuiper: Correct and Efficient GPU Programming with Dependent Types and Separation Logic. In <i>PLDI</i>. Related DSL-by-construction approach.
  - George, R. J., Yang, C., Song, P., Hou, T. Y., & Anandkumar, A. (2026). <b>Formalizing Leray–Hopf Nonuniqueness for the Unforced Navier–Stokes Equations.</b> [arXiv:2612.04720](https://arxiv.org/abs/2612.04720) · [PDF](https://arxiv.org/pdf/2612.04720). LeanPDE project page: [https://leandojo.org/leanpde.html](https://leandojo.org/leanpde.html)
  - Christiansen, D. T. <b>Functional Programming in Lean.</b> Microsoft Corporation (2023, CC BY 4.0); current version © 2023–2025 Lean FRO, LLC. [https://lean-lang.org/functional_programming_in_lean/](https://lean-lang.org/functional_programming_in_lean/)
