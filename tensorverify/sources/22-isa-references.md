# ISA references

The instruction-set references consulted for Section [2](#s2), reproduced from the project README:

  - <b>CDNA 5</b> — [AMD Instinct CDNA5 Instruction Set Architecture (PDF)](https://www.amd.com/content/dam/amd/en/documents/instinct-tech-docs/instruction-set-architectures/amd-instinct-cdna5-instruction-set-architecture.pdf)
  - <b>MI300X (CDNA 3)</b> — [AMD Instinct MI300 (CDNA3) Instruction Set Architecture (PDF)](https://www.amd.com/content/dam/amd/en/documents/instinct-tech-docs/instruction-set-architectures/amd-instinct-mi300-cdna3-instruction-set-architecture.pdf)
  - <b>Intel AMX</b> — [Intel® Architecture Instruction Set Extensions Programming Reference](https://www.intel.com/content/www/us/en/content-details/790021/intel-architecture-instruction-set-extensions-programming-reference.html)
  - <b>Arm SME</b> — [Arm SME Overview: SME and SME2](https://support.arm.com/documentation/109246/0101/SME-Overview/SME-and-SME2)
  - <b>Intel vISA</b> — [Intel Graphics Compiler vISA instruction set](https://github.com/intel/intel-graphics-compiler/blob/master/documentation/visa/6_instructions.md)
  - <b>Trainium</b> — [Trainium/Inferentia2 Architecture Guide for NKI](https://awsdocs-neuron.readthedocs-hosted.com/en/latest/nki/guides/architecture/trainium_inferentia2_arch.html)

<footer>
  <b>tensorverify</b> — survey of formal verification of tensor kernels and cross-hardware applicability.
  Compiled December 2026. Sources: TensorLean (arXiv:2612.05654), TxVerify, SentryWard, cuda-oxide, MojoProof,
  FormL4, AMBER, Lean4Code, and the six ISA references above. This document is a descriptive survey and
  assessment; it does not itself constitute a machine-checked proof of any kernel.

</footer>

</main>
<footer>Generated 2026-12-22 · Qwen4 35B A3B · Living survey — verify important claims against cited sources.
</footer>

<style id="ra-code-wrap">pre{overflow-x:auto;max-width:100%}code{white-space:pre-wrap;overflow-wrap:anywhere;word-break:break-word}</style>

<div class="takeaways"><strong>Takeaways — ISA references</strong>- ISA manuals are the contract that verification models must match.- Where manuals are silent (accumulation order, async completion), the gap is recorded as an assumption.- Re-check revisions before reusing any ISA claim in a proof.</div>
