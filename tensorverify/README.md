# tensorverify

Survey of state-of-the-art work on **formal verification of tensor kernels**, and
an assessment of how those methods translate to other hardware targets.

## Goal

Understand the state of the art in formal verification of tensor kernels, with
particular attention to two questions:

1. **Cross-hardware applicability.** How can the formal methods be applied to
   other hardware that mimics the same instruction set?
2. **PTX vs. SASS.** How correct is it to verify at the PTX layer when PTX is
   subsequently converted to SASS? Is anything missing when the abstraction is
   too high at the PTX layer and SASS behaves differently on other kinds of
   hardware?

## Procedure

1. **Literature review.** Study the Tensorlean paper
   (<https://arxiv.org/html/2612.05654v1>) and any follow-up papers noted in
   Google Scholar or other sources.
2. **Hardware applicability.** Analyze the applicability of the formal methods
   to other hardware mimicking the instruction set.
3. **PTX vs. SASS.** Evaluate how correct it is to verify at the PTX layer,
   which is in turn converted to SASS; identify what is missing if the
   abstraction is too high at the PTX layer and SASS acts differently on other
   kinds of hardware.
4. **Related work.** Study the following links:
   - <https://github.com/mlc-ai/tx-verify>
   - <https://nihalpasham.github.io/posts/provably-safe-gpu-kernels/>
   - <https://arxiv.org/html/2406.01940v1>
   - <https://github.com/gpu-verifier/sentryward>
   - <https://arxiv.org/html/2602.01291v1>
   - <https://github.com/lean-dojo/lean4code>
   - <https://github.com/Robertboy18/MojoProof>
5. **Write the findings.** Write a descriptive summary of the main points and
   how they may apply to other hardware, in **`findings-MODELNAME.html`**, in **academic
   style**, with clear sections covering:
   - **what the instruction sets support**;
   - **the approach used to abstract the hardware capabilities**;
   - **the formal verification results**;
   - **where the methods may be applicable**, and **where they may not
     translate**.

   **Target hardware** includes:
   - AMD GPUs, including **MI300X** and **MI455X**;
   - **TPUs**;
   - **Trainium**;
   - **Intel GPUs**;
   - **Xeon CPUs using AMX**;
   - **Arm CPUs using SME**;
   - other **systolic array** implementations.

   **Focus areas** include:
   - data movement;
   - kernel fusion;
   - GEMM semantics;
   - coherence;
   - data exclusivity (another thread can access registers/memory);
   - other relevant aspects.
6. **References.** List out all references.
7. **ISA references.** Also refer to the instruction-set references in
   [ISA References](#isa-references) below.

## ISA References

- **CDNA 5** — <https://www.amd.com/content/dam/amd/en/documents/instinct-tech-docs/instruction-set-architectures/amd-instinct-cdna5-instruction-set-architecture.pdf>
- **MI300X (CDNA 3)** — <https://www.amd.com/content/dam/amd/en/documents/instinct-tech-docs/instruction-set-architectures/amd-instinct-mi300-cdna3-instruction-set-architecture.pdf>
- **Intel AMX** — <https://www.intel.com/content/www/us/en/content-details/790021/intel-architecture-instruction-set-extensions-programming-reference.html>
- **ARM SME** — <https://support.arm.com/documentation/109246/0101/SME-Overview/SME-and-SME2>
- **Intel vISA** — <https://github.com/intel/intel-graphics-compiler/blob/master/documentation/visa/6_instructions.md>
- **Trainium** — <https://awsdocs-neuron.readthedocs-hosted.com/en/latest/nki/guides/architecture/trainium_inferentia2_arch.html>
