# 14. Textbook CPUs: MIPS and RISC-V

**Gist.** MIPS and RISC-V are the two textbook load/store ISAs: fixed-width instructions, register
operands only, ALU ops on registers, memory touched only by load/store. The datapath is one fetch →
decode → execute cycle over a register file, with the PC+4 increment and the mux choosing among
ALU result, memory data, and next PC. Everything else in this atlas (x86, GPUs, accelerators) is a
variation on or reaction against this baseline. Operand-placement classes (register-register vs
register-memory vs memory-memory) are compared in isagent ch. 18.

**Where the detail lives.** Full textbook treatment — per-stage pipeline contracts, the circuits
under them, and worked examples: [appendix — textbook CPUs](../appendix/index.html#4-textbook-cpus-mips-and-risc-v).
Adjacent homes: `isagent` (per-family catalogs), `aihw` (microarchitecture).
