# 16 · Disassembler & assembly-generation sources + opcode encoding bitfields

> **Directive:** isagent — objdump/LLVM disassembler & assembly-generation sources + opcode encoding bitfields. Every ISA family inventoried in isagent gets both link sets (GNU Binutils + LLVM) or an honest recorded gap. Encoding bitfields are documented per family in the injected `## Encoding & bitfields` sections of chapters 03/04/05/06/07/08/09/10/11/13; this chapter carries the full link matrix, pinned refs, and the gap ledger.

<table>
<thead><tr><th>Ref</th><th>Pin</th><th>Verified</th></tr></thead>
<tbody>
<tr><td>GNU Binutils (binutils-gdb)</td><td><code>binutils-2_47</code> (commit <code>6ce87bbc521cf46eaee9a1f7ef61cee2cdfb3e32</code>)</td><td>2026-12-17 — per-file blob URLs probed HTTP 200 on sourceware cgit</td></tr>
<tr><td>LLVM (llvm-project)</td><td><code>llvmorg-23.1.8</code> (commit <code>8bd1f7f0e77138b8a5a310dd1d74e74510aa32a3</code>)</td><td>2026-12-17 — GitHub blob URLs probed HTTP 200</td></tr>
<tr><td>QEMU</td><td>master @ 2026-12-17</td><td>2026-12-17 — GitLab tree API, 200 for every target/ dir cited</td></tr>
</tbody>
</table>

<h2>16.1 Link matrix (per ISA family)</h2>

<p>Exact filenames verified present at the pinned refs (not assumed). Disassembler = the objdump-side source files; assembly-generation = the gas/LLVM-MC source files.</p>

<h3>x86-64 (incl. AVX-512, AMX, APX)</h3>

<ul>
<li><strong>objdump disassembler:</strong> <a href='https://sourceware.org/git/?p=binutils-gdb.git;a=blob;f=opcodes/i386-dis.c;hb=binutils-2_47'>opcodes/i386-dis.c</a> — disassembler core: prefix walk, opcode-map tables, VEX/EVEX bit extraction</li>
<li><strong>objdump disassembler:</strong> <a href='https://sourceware.org/git/?p=binutils-gdb.git;a=blob;f=opcodes/i386-dis-evex.h;hb=binutils-2_47'>opcodes/i386-dis-evex.h</a> — main EVEX dis386 table (evex_table[][256])</li>
<li><strong>objdump disassembler:</strong> <a href='https://sourceware.org/git/?p=binutils-gdb.git;a=blob;f=opcodes/i386-dis-evex-len.h;hb=binutils-2_47'>opcodes/i386-dis-evex-len.h</a> — EVEX length tables</li>
<li><strong>objdump disassembler:</strong> <a href='https://sourceware.org/git/?p=binutils-gdb.git;a=blob;f=opcodes/i386-dis-evex-mod.h;hb=binutils-2_47'>opcodes/i386-dis-evex-mod.h</a> — MOD_EVEX_MAP4_* ModRM forms</li>
<li><strong>objdump disassembler:</strong> <a href='https://sourceware.org/git/?p=binutils-gdb.git;a=blob;f=opcodes/i386-dis-evex-prefix.h;hb=binutils-2_47'>opcodes/i386-dis-evex-prefix.h</a> — PREFIX_EVEX_* prefix forms</li>
<li><strong>objdump disassembler:</strong> <a href='https://sourceware.org/git/?p=binutils-gdb.git;a=blob;f=opcodes/i386-dis-evex-reg.h;hb=binutils-2_47'>opcodes/i386-dis-evex-reg.h</a> — REG_EVEX_* register-index forms</li>
<li><strong>objdump disassembler:</strong> <a href='https://sourceware.org/git/?p=binutils-gdb.git;a=blob;f=opcodes/i386-dis-evex-w.h;hb=binutils-2_47'>opcodes/i386-dis-evex-w.h</a> — EVEX_W_* W-bit forms</li>
<li><strong>objdump disassembler:</strong> <a href='https://sourceware.org/git/?p=binutils-gdb.git;a=blob;f=opcodes/i386-dis-evex-x86-64.h;hb=binutils-2_47'>opcodes/i386-dis-evex-x86-64.h</a> — X86_64_EVEX_* 64-bit-mode tables</li>
<li><strong>assembly generation (gas/BFD):</strong> <a href='https://sourceware.org/git/?p=binutils-gdb.git;a=blob;f=gas/config/tc-i386.c;hb=binutils-2_47'>gas/config/tc-i386.c</a> — gas x86 assembler backend (operand/encoding driver)</li>
<li><strong>assembly generation (gas/BFD):</strong> <a href='https://sourceware.org/git/?p=binutils-gdb.git;a=blob;f=opcodes/i386-opc.tbl;hb=binutils-2_47'>opcodes/i386-opc.tbl</a> — opcode table: encoding, operands, CPU features</li>
<li><strong>assembly generation (gas/BFD):</strong> <a href='https://sourceware.org/git/?p=binutils-gdb.git;a=blob;f=opcodes/i386-tbl.h;hb=binutils-2_47'>opcodes/i386-tbl.h</a> — generated opcode tables</li>
<li><strong>assembly generation (gas/BFD):</strong> <a href='https://sourceware.org/git/?p=binutils-gdb.git;a=blob;f=include/opcode/i386.h;hb=binutils-2_47'>include/opcode/i386.h</a> — i386_opcode / ModRM/SIB/REX field macros</li>
</ul>
<ul>
<li><strong>LLVM disassembler:</strong> <a href='https://github.com/llvm/llvm-project/blob/8bd1f7f0e77138b8a5a310dd1d74e74510aa32a3/llvm/lib/Target/X86/Disassembler/X86Disassembler.cpp'>llvm/lib/Target/X86/Disassembler/X86Disassembler.cpp</a> — the whole X86 decoder lives in this one file: readPrefixes(), readSIB(), readModRM(), readOpcode(), readImmediate()</li>
<li><strong>LLVM disassembler:</strong> <a href='https://github.com/llvm/llvm-project/blob/8bd1f7f0e77138b8a5a310dd1d74e74510aa32a3/llvm/lib/Target/X86/Disassembler/X86DisassemblerDecoder.h'>llvm/lib/Target/X86/Disassembler/X86DisassemblerDecoder.h</a> — decoder interfaces (note: the X86DisassemblerDecoderCommon.h named in its header comment does not exist at this tag — stale comment, recorded honestly)</li>
<li><strong>LLVM assembly emission / encodings:</strong> <a href='https://github.com/llvm/llvm-project/blob/8bd1f7f0e77138b8a5a310dd1d74e74510aa32a3/llvm/lib/Target/X86/MCTargetDesc/X86MCCodeEmitter.cpp'>llvm/lib/Target/X86/MCTargetDesc/X86MCCodeEmitter.cpp</a> — MC layer: bytes to object</li>
<li><strong>LLVM assembly emission / encodings:</strong> <a href='https://github.com/llvm/llvm-project/blob/8bd1f7f0e77138b8a5a310dd1d74e74510aa32a3/llvm/lib/Target/X86/AsmParser/X86AsmParser.cpp'>llvm/lib/Target/X86/AsmParser/X86AsmParser.cpp</a> — assembly parsing</li>
<li><strong>LLVM assembly emission / encodings:</strong> <a href='https://github.com/llvm/llvm-project/blob/8bd1f7f0e77138b8a5a310dd1d74e74510aa32a3/llvm/lib/Target/X86/X86InstrFormats.td'>llvm/lib/Target/X86/X86InstrFormats.td</a> — instruction format classes: Format, Map (L16/155/172), X86Inst<bits<8> opcod> (L206)</li>
<li><strong>LLVM assembly emission / encodings:</strong> <a href='https://github.com/llvm/llvm-project/blob/8bd1f7f0e77138b8a5a310dd1d74e74510aa32a3/llvm/lib/Target/X86/X86InstrInfo.td'>llvm/lib/Target/X86/X86InstrInfo.td</a> — instruction definitions</li>
</ul>
<ul>
<li><strong>QEMU reference decoder:</strong> <a href='https://gitlab.com/qemu-project/qemu/-/blob/master/target/i386/tcg/translate.c'>target/i386/tcg/translate.c</a> — QEMU x86 TCG translator (reference decoder)</li>
<li><strong>QEMU reference decoder:</strong> <a href='https://gitlab.com/qemu-project/qemu/-/blob/master/target/i386/tcg/decode-new.c.inc'>target/i386/tcg/decode-new.c.inc</a> — generated decode trees</li>
</ul>
<p><strong>GNU vs LLVM:</strong> GNU and LLVM agree on ModR/M/SIB/REX (both derive from the Intel SDM). Divergence is in table generation: GNU generates i386-tbl.h from i386-opc.tbl at build time; LLVM encodes the same maps as TableGen classes (Format/Map/X86Inst) and decodes with a hand-written byte walker in X86Disassembler.cpp.</p>

<h3>AArch64 (incl. SVE/SVE2, SME/SME2)</h3>

<ul>
<li><strong>objdump disassembler:</strong> <a href='https://sourceware.org/git/?p=binutils-gdb.git;a=blob;f=opcodes/aarch64-dis.c;hb=binutils-2_47'>opcodes/aarch64-dis.c</a> — disassembler core</li>
<li><strong>objdump disassembler:</strong> <a href='https://sourceware.org/git/?p=binutils-gdb.git;a=blob;f=opcodes/aarch64-tbl.h;hb=binutils-2_47'>opcodes/aarch64-tbl.h</a> — generated opcode/encoding tables</li>
<li><strong>objdump disassembler:</strong> <a href='https://sourceware.org/git/?p=binutils-gdb.git;a=blob;f=opcodes/aarch64-opc.c;hb=binutils-2_47'>opcodes/aarch64-opc.c</a> — opcode matching + operand decode helpers</li>
<li><strong>assembly generation (gas/BFD):</strong> <a href='https://sourceware.org/git/?p=binutils-gdb.git;a=blob;f=gas/config/tc-aarch64.c;hb=binutils-2_47'>gas/config/tc-aarch64.c</a> — gas AArch64 assembler backend</li>
<li><strong>assembly generation (gas/BFD):</strong> <a href='https://sourceware.org/git/?p=binutils-gdb.git;a=blob;f=opcodes/aarch64-asm-2.c;hb=binutils-2_47'>opcodes/aarch64-asm-2.c</a> — generated asm/encoding support</li>
<li><strong>assembly generation (gas/BFD):</strong> <a href='https://sourceware.org/git/?p=binutils-gdb.git;a=blob;f=include/opcode/aarch64.h;hb=binutils-2_47'>include/opcode/aarch64.h</a> — enum aarch64_insn_class (L1104), opcode enumerators (L1236+)</li>
</ul>
<ul>
<li><strong>LLVM disassembler:</strong> <a href='https://github.com/llvm/llvm-project/blob/8bd1f7f0e77138b8a5a310dd1d74e74510aa32a3/llvm/lib/Target/AArch64/Disassembler/AArch64Disassembler.cpp'>llvm/lib/Target/AArch64/Disassembler/AArch64Disassembler.cpp</a> — MC disassembler entry</li>
<li><strong>LLVM assembly emission / encodings:</strong> <a href='https://github.com/llvm/llvm-project/blob/8bd1f7f0e77138b8a5a310dd1d74e74510aa32a3/llvm/lib/Target/AArch64/MCTargetDesc/AArch64MCCodeEmitter.cpp'>llvm/lib/Target/AArch64/MCTargetDesc/AArch64MCCodeEmitter.cpp</a> — MC layer</li>
<li><strong>LLVM assembly emission / encodings:</strong> <a href='https://github.com/llvm/llvm-project/blob/8bd1f7f0e77138b8a5a310dd1d74e74510aa32a3/llvm/lib/Target/AArch64/AsmParser/AArch64AsmParser.cpp'>llvm/lib/Target/AArch64/AsmParser/AArch64AsmParser.cpp</a> — assembly parsing</li>
<li><strong>LLVM assembly emission / encodings:</strong> <a href='https://github.com/llvm/llvm-project/blob/8bd1f7f0e77138b8a5a310dd1d74e74510aa32a3/llvm/lib/Target/AArch64/AArch64InstrFormats.td'>llvm/lib/Target/AArch64/AArch64InstrFormats.td</a> — field bits<32> Inst (L85); literal Inst{31-22} bit patterns (e.g. L1839) — the encoding bitfields are written inline in TableGen</li>
<li><strong>LLVM assembly emission / encodings:</strong> <a href='https://github.com/llvm/llvm-project/blob/8bd1f7f0e77138b8a5a310dd1d74e74510aa32a3/llvm/lib/Target/AArch64/AArch64InstrInfo.td'>llvm/lib/Target/AArch64/AArch64InstrInfo.td</a> — instruction definitions</li>
</ul>
<ul>
<li><strong>QEMU reference decoder:</strong> <a href='https://gitlab.com/qemu-project/qemu/-/blob/master/target/arm/tcg/translate.c'>target/arm/tcg/translate.c</a> — QEMU AArch64/AArch32 TCG translator</li>
<li><strong>QEMU reference decoder:</strong> <a href='https://gitlab.com/qemu-project/qemu/-/blob/master/target/arm/tcg/a64.decode'>target/arm/tcg/a64.decode</a> — AArch64 64-bit decode spec (decodetree)</li>
<li><strong>QEMU reference decoder:</strong> <a href='https://gitlab.com/qemu-project/qemu/-/blob/master/target/arm/tcg/translate-a64.c'>target/arm/tcg/translate-a64.c</a> — AArch64 64-bit translation</li>
</ul>
<p><strong>GNU vs LLVM:</strong> GNU keeps hand-maintained .tbl sources generated into aarch64-tbl.h; LLVM writes the same bit patterns as TableGen let Inst{...} literals. Both mirror the Arm ARM encoding diagrams.</p>

<h3>RISC-V (base + V + matrix extensions)</h3>

<ul>
<li><strong>objdump disassembler:</strong> <a href='https://sourceware.org/git/?p=binutils-gdb.git;a=blob;f=opcodes/riscv-dis.c;hb=binutils-2_47'>opcodes/riscv-dis.c</a> — disassembler core</li>
<li><strong>objdump disassembler:</strong> <a href='https://sourceware.org/git/?p=binutils-gdb.git;a=blob;f=opcodes/riscv-opc.c;hb=binutils-2_47'>opcodes/riscv-opc.c</a> — opcode table (MATCH_/MASK_ pairs)</li>
<li><strong>objdump disassembler:</strong> <a href='https://sourceware.org/git/?p=binutils-gdb.git;a=blob;f=include/opcode/riscv-opc.h;hb=binutils-2_47'>include/opcode/riscv-opc.h</a> — generated MATCH_/MASK_ macros, e.g. MASK_SLLI_RV32 0xfe00707f, MASK_ADD 0x00000033</li>
<li><strong>assembly generation (gas/BFD):</strong> <a href='https://sourceware.org/git/?p=binutils-gdb.git;a=blob;f=gas/config/tc-riscv.c;hb=binutils-2_47'>gas/config/tc-riscv.c</a> — gas RISC-V assembler backend</li>
</ul>
<ul>
<li><strong>LLVM disassembler:</strong> <a href='https://github.com/llvm/llvm-project/blob/8bd1f7f0e77138b8a5a310dd1d74e74510aa32a3/llvm/lib/Target/RISCV/Disassembler/RISCVDisassembler.cpp'>llvm/lib/Target/RISCV/Disassembler/RISCVDisassembler.cpp</a> — MC disassembler entry</li>
<li><strong>LLVM assembly emission / encodings:</strong> <a href='https://github.com/llvm/llvm-project/blob/8bd1f7f0e77138b8a5a310dd1d74e74510aa32a3/llvm/lib/Target/RISCV/MCTargetDesc/RISCVMCCodeEmitter.cpp'>llvm/lib/Target/RISCV/MCTargetDesc/RISCVMCCodeEmitter.cpp</a> — MC layer</li>
<li><strong>LLVM assembly emission / encodings:</strong> <a href='https://github.com/llvm/llvm-project/blob/8bd1f7f0e77138b8a5a310dd1d74e74510aa32a3/llvm/lib/Target/RISCV/AsmParser/RISCVAsmParser.cpp'>llvm/lib/Target/RISCV/AsmParser/RISCVAsmParser.cpp</a> — assembly parsing</li>
<li><strong>LLVM assembly emission / encodings:</strong> <a href='https://github.com/llvm/llvm-project/blob/8bd1f7f0e77138b8a5a310dd1d74e74510aa32a3/llvm/lib/Target/RISCV/RISCVInstrFormats.td'>llvm/lib/Target/RISCV/RISCVInstrFormats.td</a> — RISCVOpcode class (L121): opcode[6:0], rd[11:7], funct3[14:12], rs1[19:15], rs2[24:20], funct7[31:25]; OPC_* constants (L137+)</li>
<li><strong>LLVM assembly emission / encodings:</strong> <a href='https://github.com/llvm/llvm-project/blob/8bd1f7f0e77138b8a5a310dd1d74e74510aa32a3/llvm/lib/Target/RISCV/RISCVInstrInfo.td'>llvm/lib/Target/RISCV/RISCVInstrInfo.td</a> — instruction definitions</li>
</ul>
<ul>
<li><strong>QEMU reference decoder:</strong> <a href='https://gitlab.com/qemu-project/qemu/-/blob/master/target/riscv/tcg/translate.c'>target/riscv/tcg/translate.c</a> — QEMU RISC-V TCG translator</li>
<li><strong>QEMU reference decoder:</strong> <a href='https://gitlab.com/qemu-project/qemu/-/blob/master/target/riscv/insn32.decode'>target/riscv/insn32.decode</a> — RV 32-bit decode spec (decodetree)</li>
</ul>
<p><strong>GNU vs LLVM:</strong> GNU and LLVM agree on the base frame (both follow the RISC-V spec). GNU's MASK_/MATCH_ macros are generated from riscv-opc.c; LLVM's TableGen RISCVOpcode class encodes the same fields.</p>

<h3>POWER (POWER8-POWER12, PowerNV/pseries)</h3>

<ul>
<li><strong>objdump disassembler:</strong> <a href='https://sourceware.org/git/?p=binutils-gdb.git;a=blob;f=opcodes/ppc-dis.c;hb=binutils-2_47'>opcodes/ppc-dis.c</a> — disassembler core</li>
<li><strong>objdump disassembler:</strong> <a href='https://sourceware.org/git/?p=binutils-gdb.git;a=blob;f=opcodes/ppc-opc.c;hb=binutils-2_47'>opcodes/ppc-opc.c</a> — opcode table: powerpc_opcodes[] (L5330), powerpc_microcode_table, powerpc_flags</li>
<li><strong>objdump disassembler:</strong> <a href='https://sourceware.org/git/?p=binutils-gdb.git;a=blob;f=include/opcode/ppc.h;hb=binutils-2_47'>include/opcode/ppc.h</a> — struct powerpc_opcode (L41), struct powerpc_operands (L44)</li>
<li><strong>assembly generation (gas/BFD):</strong> <a href='https://sourceware.org/git/?p=binutils-gdb.git;a=blob;f=gas/config/tc-ppc.c;hb=binutils-2_47'>gas/config/tc-ppc.c</a> — gas POWER assembler backend</li>
</ul>
<ul>
<li><strong>LLVM disassembler:</strong> <a href='https://github.com/llvm/llvm-project/blob/8bd1f7f0e77138b8a5a310dd1d74e74510aa32a3/llvm/lib/Target/PowerPC/Disassembler/PPCDisassembler.cpp'>llvm/lib/Target/PowerPC/Disassembler/PPCDisassembler.cpp</a> — MC disassembler entry</li>
<li><strong>LLVM assembly emission / encodings:</strong> <a href='https://github.com/llvm/llvm-project/blob/8bd1f7f0e77138b8a5a310dd1d74e74510aa32a3/llvm/lib/Target/PowerPC/MCTargetDesc/PPCMCCodeEmitter.cpp'>llvm/lib/Target/PowerPC/MCTargetDesc/PPCMCCodeEmitter.cpp</a> — MC layer</li>
<li><strong>LLVM assembly emission / encodings:</strong> <a href='https://github.com/llvm/llvm-project/blob/8bd1f7f0e77138b8a5a310dd1d74e74510aa32a3/llvm/lib/Target/PowerPC/AsmParser/PPCAsmParser.cpp'>llvm/lib/Target/PowerPC/AsmParser/PPCAsmParser.cpp</a> — assembly parsing</li>
<li><strong>LLVM assembly emission / encodings:</strong> <a href='https://github.com/llvm/llvm-project/blob/8bd1f7f0e77138b8a5a310dd1d74e74510aa32a3/llvm/lib/Target/PowerPC/PPCInstrFormats.td'>llvm/lib/Target/PowerPC/PPCInstrFormats.td</a> — class I<bits<6> opcode,...> (L13) — the 6-bit major opcode field</li>
<li><strong>LLVM assembly emission / encodings:</strong> <a href='https://github.com/llvm/llvm-project/blob/8bd1f7f0e77138b8a5a310dd1d74e74510aa32a3/llvm/lib/Target/PowerPC/PPCInstrInfo.td'>llvm/lib/Target/PowerPC/PPCInstrInfo.td</a> — instruction definitions</li>
</ul>
<ul>
<li><strong>QEMU reference decoder:</strong> <a href='https://gitlab.com/qemu-project/qemu/-/blob/master/target/ppc/translate.c'>target/ppc/translate.c</a> — QEMU POWER TCG translator</li>
<li><strong>QEMU reference decoder:</strong> <a href='https://gitlab.com/qemu-project/qemu/-/blob/master/target/ppc/insn32.decode'>target/ppc/insn32.decode</a> — POWER 32-bit decode spec (decodetree)</li>
<li><strong>QEMU reference decoder:</strong> <a href='https://gitlab.com/qemu-project/qemu/-/blob/master/target/ppc/insn64.decode'>target/ppc/insn64.decode</a> — POWER 64-bit decode spec (decodetree)</li>
<li><strong>QEMU reference decoder:</strong> <a href='https://gitlab.com/qemu-project/qemu/-/blob/master/target/ppc/cpu_init.c'>target/ppc/cpu_init.c</a> — POWER CPU init / decode registration</li>
</ul>
<p><strong>GNU vs LLVM:</strong> GNU and LLVM agree on the 6-bit major opcode (both follow the ISA v3.0/3.1 diagrams). GNU's table is generated from ppc-opc.c; LLVM's from PPCInstrFormats.td.</p>

<h3>s390x (z/Architecture, incl. CPACF)</h3>

<ul>
<li><strong>objdump disassembler:</strong> <a href='https://sourceware.org/git/?p=binutils-gdb.git;a=blob;f=opcodes/s390-dis.c;hb=binutils-2_47'>opcodes/s390-dis.c</a> — disassembler core</li>
<li><strong>objdump disassembler:</strong> <a href='https://sourceware.org/git/?p=binutils-gdb.git;a=blob;f=opcodes/s390-opc.txt;hb=binutils-2_47'>opcodes/s390-opc.txt</a> — opcode table in text form: format names (RR_VVV, RRE, RRR, RRD, RXE, RSY, RSY-a, ...) + operand lists</li>
<li><strong>objdump disassembler:</strong> <a href='https://sourceware.org/git/?p=binutils-gdb.git;a=blob;f=opcodes/s390-mkopc.c;hb=binutils-2_47'>opcodes/s390-mkopc.c</a> — generates s390-opc.c from s390-opc.txt at build time</li>
<li><strong>assembly generation (gas/BFD):</strong> <a href='https://sourceware.org/git/?p=binutils-gdb.git;a=blob;f=gas/config/tc-s390.c;hb=binutils-2_47'>gas/config/tc-s390.c</a> — gas s390 assembler backend</li>
<li><strong>assembly generation (gas/BFD):</strong> <a href='https://sourceware.org/git/?p=binutils-gdb.git;a=blob;f=opcodes/s390-opc.c;hb=binutils-2_47'>opcodes/s390-opc.c</a> — generated opcode table</li>
</ul>
<ul>
<li><strong>LLVM disassembler:</strong> <a href='https://github.com/llvm/llvm-project/blob/8bd1f7f0e77138b8a5a310dd1d74e74510aa32a3/llvm/lib/Target/SystemZ/Disassembler/SystemZDisassembler.cpp'>llvm/lib/Target/SystemZ/Disassembler/SystemZDisassembler.cpp</a> — MC disassembler entry</li>
<li><strong>LLVM assembly emission / encodings:</strong> <a href='https://github.com/llvm/llvm-project/blob/8bd1f7f0e77138b8a5a310dd1d74e74510aa32a3/llvm/lib/Target/SystemZ/MCTargetDesc/SystemZMCCodeEmitter.cpp'>llvm/lib/Target/SystemZ/MCTargetDesc/SystemZMCCodeEmitter.cpp</a> — MC layer</li>
<li><strong>LLVM assembly emission / encodings:</strong> <a href='https://github.com/llvm/llvm-project/blob/8bd1f7f0e77138b8a5a310dd1d74e74510aa32a3/llvm/lib/Target/SystemZ/AsmParser/SystemZAsmParser.cpp'>llvm/lib/Target/SystemZ/AsmParser/SystemZAsmParser.cpp</a> — assembly parsing</li>
<li><strong>LLVM assembly emission / encodings:</strong> <a href='https://github.com/llvm/llvm-project/blob/8bd1f7f0e77138b8a5a310dd1d74e74510aa32a3/llvm/lib/Target/SystemZ/SystemZInstrFormats.td'>llvm/lib/Target/SystemZ/SystemZInstrFormats.td</a> — class InstSystemZ (L13) — format classes per encoding form</li>
<li><strong>LLVM assembly emission / encodings:</strong> <a href='https://github.com/llvm/llvm-project/blob/8bd1f7f0e77138b8a5a310dd1d74e74510aa32a3/llvm/lib/Target/SystemZ/SystemZInstrInfo.td'>llvm/lib/Target/SystemZ/SystemZInstrInfo.td</a> — instruction definitions</li>
</ul>
<ul>
<li><strong>QEMU reference decoder:</strong> <a href='https://gitlab.com/qemu-project/qemu/-/blob/master/target/s390x/tcg/translate.c'>target/s390x/tcg/translate.c</a> — QEMU s390x TCG translator</li>
<li><strong>QEMU reference decoder:</strong> <a href='https://gitlab.com/qemu-project/qemu/-/blob/master/target/s390x/tcg/translate_vx.c.inc'>target/s390x/tcg/translate_vx.c.inc</a> — s390x vector translation</li>
</ul>
<p><strong>GNU vs LLVM:</strong> GNU keeps the table in human-readable s390-opc.txt (generated to C); LLVM mirrors the same formats as TableGen format classes. Both follow the IBM z Principles of Operation.</p>

<h3>MIPS (incl. nanoMIPS, microMIPS)</h3>

<ul>
<li><strong>objdump disassembler:</strong> <a href='https://sourceware.org/git/?p=binutils-gdb.git;a=blob;f=opcodes/mips-dis.c;hb=binutils-2_47'>opcodes/mips-dis.c</a> — disassembler core</li>
<li><strong>objdump disassembler:</strong> <a href='https://sourceware.org/git/?p=binutils-gdb.git;a=blob;f=opcodes/mips-opc.c;hb=binutils-2_47'>opcodes/mips-opc.c</a> — opcode table: mips_builtin_opcodes[] (L445)</li>
<li><strong>objdump disassembler:</strong> <a href='https://sourceware.org/git/?p=binutils-gdb.git;a=blob;f=opcodes/mips-formats.h;hb=binutils-2_47'>opcodes/mips-formats.h</a> — operand format macros (INT_BIAS, UINT, SINT, ...)</li>
<li><strong>assembly generation (gas/BFD):</strong> <a href='https://sourceware.org/git/?p=binutils-gdb.git;a=blob;f=gas/config/tc-mips.c;hb=binutils-2_47'>gas/config/tc-mips.c</a> — gas MIPS assembler backend</li>
</ul>
<ul>
<li><strong>LLVM disassembler:</strong> <a href='https://github.com/llvm/llvm-project/blob/8bd1f7f0e77138b8a5a310dd1d74e74510aa32a3/llvm/lib/Target/Mips/Disassembler/MipsDisassembler.cpp'>llvm/lib/Target/Mips/Disassembler/MipsDisassembler.cpp</a> — MC disassembler entry</li>
<li><strong>LLVM assembly emission / encodings:</strong> <a href='https://github.com/llvm/llvm-project/blob/8bd1f7f0e77138b8a5a310dd1d74e74510aa32a3/llvm/lib/Target/Mips/MCTargetDesc/MipsMCCodeEmitter.cpp'>llvm/lib/Target/Mips/MCTargetDesc/MipsMCCodeEmitter.cpp</a> — MC layer</li>
<li><strong>LLVM assembly emission / encodings:</strong> <a href='https://github.com/llvm/llvm-project/blob/8bd1f7f0e77138b8a5a310dd1d74e74510aa32a3/llvm/lib/Target/Mips/AsmParser/MipsAsmParser.cpp'>llvm/lib/Target/Mips/AsmParser/MipsAsmParser.cpp</a> — assembly parsing</li>
<li><strong>LLVM assembly emission / encodings:</strong> <a href='https://github.com/llvm/llvm-project/blob/8bd1f7f0e77138b8a5a310dd1d74e74510aa32a3/llvm/lib/Target/Mips/MipsInstrFormats.td'>llvm/lib/Target/Mips/MipsInstrFormats.td</a> — instruction format classes</li>
<li><strong>LLVM assembly emission / encodings:</strong> <a href='https://github.com/llvm/llvm-project/blob/8bd1f7f0e77138b8a5a310dd1d74e74510aa32a3/llvm/lib/Target/Mips/MipsInstrInfo.td'>llvm/lib/Target/Mips/MipsInstrInfo.td</a> — instruction definitions</li>
</ul>
<ul>
<li><strong>QEMU reference decoder:</strong> <a href='https://gitlab.com/qemu-project/qemu/-/blob/master/target/mips/tcg/translate.c'>target/mips/tcg/translate.c</a> — QEMU MIPS TCG translator</li>
<li><strong>QEMU reference decoder:</strong> <a href='https://gitlab.com/qemu-project/qemu/-/blob/master/target/mips/tcg/nanomips_translate.c'>target/mips/tcg/nanomips_translate.c</a> — nanoMIPS translation</li>
<li><strong>QEMU reference decoder:</strong> <a href='https://gitlab.com/qemu-project/qemu/-/blob/master/target/mips/tcg/micromips_translate.c'>target/mips/tcg/micromips_translate.c</a> — microMIPS translation</li>
</ul>
<p><strong>GNU vs LLVM:</strong> GNU and LLVM agree on the 6-bit major opcode (MIPS Architecture Vol II). GNU's table is mips_builtin_opcodes[]; LLVM's is TableGen format classes.</p>

<h3>LoongArch (LA32R/LA64R)</h3>

<ul>
<li><strong>objdump disassembler:</strong> <a href='https://sourceware.org/git/?p=binutils-gdb.git;a=blob;f=opcodes/loongarch-dis.c;hb=binutils-2_47'>opcodes/loongarch-dis.c</a> — disassembler core</li>
<li><strong>objdump disassembler:</strong> <a href='https://sourceware.org/git/?p=binutils-gdb.git;a=blob;f=opcodes/loongarch-opc.c;hb=binutils-2_47'>opcodes/loongarch-opc.c</a> — opcode tables: loongarch_macro_opcodes (L428), loongarch_ext_macro_opcodes, loongarch_base_ext_opcodes, loongarch_rixi_opcodes, ...</li>
<li><strong>objdump disassembler:</strong> <a href='https://sourceware.org/git/?p=binutils-gdb.git;a=blob;f=opcodes/loongarch-coder.c;hb=binutils-2_47'>opcodes/loongarch-coder.c</a> — encoding/decoding helpers</li>
<li><strong>assembly generation (gas/BFD):</strong> <a href='https://sourceware.org/git/?p=binutils-gdb.git;a=blob;f=gas/config/tc-loongarch.c;hb=binutils-2_47'>gas/config/tc-loongarch.c</a> — gas LoongArch assembler backend</li>
</ul>
<ul>
<li><strong>LLVM disassembler:</strong> <a href='https://github.com/llvm/llvm-project/blob/8bd1f7f0e77138b8a5a310dd1d74e74510aa32a3/llvm/lib/Target/LoongArch/Disassembler/LoongArchDisassembler.cpp'>llvm/lib/Target/LoongArch/Disassembler/LoongArchDisassembler.cpp</a> — MC disassembler entry</li>
<li><strong>LLVM assembly emission / encodings:</strong> <a href='https://github.com/llvm/llvm-project/blob/8bd1f7f0e77138b8a5a310dd1d74e74510aa32a3/llvm/lib/Target/LoongArch/MCTargetDesc/LoongArchMCCodeEmitter.cpp'>llvm/lib/Target/LoongArch/MCTargetDesc/LoongArchMCCodeEmitter.cpp</a> — MC layer</li>
<li><strong>LLVM assembly emission / encodings:</strong> <a href='https://github.com/llvm/llvm-project/blob/8bd1f7f0e77138b8a5a310dd1d74e74510aa32a3/llvm/lib/Target/LoongArch/AsmParser/LoongArchAsmParser.cpp'>llvm/lib/Target/LoongArch/AsmParser/LoongArchAsmParser.cpp</a> — assembly parsing</li>
<li><strong>LLVM assembly emission / encodings:</strong> <a href='https://github.com/llvm/llvm-project/blob/8bd1f7f0e77138b8a5a310dd1d74e74510aa32a3/llvm/lib/Target/LoongArch/LoongArchInstrFormats.td'>llvm/lib/Target/LoongArch/LoongArchInstrFormats.td</a> — instruction format classes</li>
<li><strong>LLVM assembly emission / encodings:</strong> <a href='https://github.com/llvm/llvm-project/blob/8bd1f7f0e77138b8a5a310dd1d74e74510aa32a3/llvm/lib/Target/LoongArch/LoongArchInstrInfo.td'>llvm/lib/Target/LoongArch/LoongArchInstrInfo.td</a> — instruction definitions</li>
</ul>
<ul>
<li><strong>QEMU reference decoder:</strong> <a href='https://gitlab.com/qemu-project/qemu/-/blob/master/target/loongarch/tcg/translate.c'>target/loongarch/tcg/translate.c</a> — QEMU LoongArch TCG translator</li>
</ul>
<p><strong>GNU vs LLVM:</strong> GNU and LLVM agree on the 19-bit instruction space (LoongArch spec). GNU's tables are the loongarch_*_opcodes arrays; LLVM's are TableGen format classes.</p>

<h3>SPARC32 / SPARC64 (V9)</h3>

<ul>
<li><strong>objdump disassembler:</strong> <a href='https://sourceware.org/git/?p=binutils-gdb.git;a=blob;f=opcodes/sparc-dis.c;hb=binutils-2_47'>opcodes/sparc-dis.c</a> — disassembler core</li>
<li><strong>objdump disassembler:</strong> <a href='https://sourceware.org/git/?p=binutils-gdb.git;a=blob;f=opcodes/sparc-opc.c;hb=binutils-2_47'>opcodes/sparc-opc.c</a> — opcode tables: sparc_opcode_archs[] (L133), sparc_opcode_v8, sparc_opcode_v9, ...</li>
<li><strong>assembly generation (gas/BFD):</strong> <a href='https://sourceware.org/git/?p=binutils-gdb.git;a=blob;f=gas/config/tc-sparc.c;hb=binutils-2_47'>gas/config/tc-sparc.c</a> — gas SPARC assembler backend</li>
<li><strong>assembly generation (gas/BFD):</strong> <a href='https://sourceware.org/git/?p=binutils-gdb.git;a=blob;f=include/opcode/sparc.h;hb=binutils-2_47'>include/opcode/sparc.h</a> — struct pa_opcode (L38), struct sparc_opcode (L41)</li>
</ul>
<ul>
<li><strong>LLVM disassembler:</strong> <a href='https://github.com/llvm/llvm-project/blob/8bd1f7f0e77138b8a5a310dd1d74e74510aa32a3/llvm/lib/Target/Sparc/Disassembler/SparcDisassembler.cpp'>llvm/lib/Target/Sparc/Disassembler/SparcDisassembler.cpp</a> — MC disassembler entry</li>
<li><strong>LLVM assembly emission / encodings:</strong> <a href='https://github.com/llvm/llvm-project/blob/8bd1f7f0e77138b8a5a310dd1d74e74510aa32a3/llvm/lib/Target/Sparc/MCTargetDesc/SparcMCCodeEmitter.cpp'>llvm/lib/Target/Sparc/MCTargetDesc/SparcMCCodeEmitter.cpp</a> — MC layer</li>
<li><strong>LLVM assembly emission / encodings:</strong> <a href='https://github.com/llvm/llvm-project/blob/8bd1f7f0e77138b8a5a310dd1d74e74510aa32a3/llvm/lib/Target/Sparc/AsmParser/SparcAsmParser.cpp'>llvm/lib/Target/Sparc/AsmParser/SparcAsmParser.cpp</a> — assembly parsing</li>
<li><strong>LLVM assembly emission / encodings:</strong> <a href='https://github.com/llvm/llvm-project/blob/8bd1f7f0e77138b8a5a310dd1d74e74510aa32a3/llvm/lib/Target/Sparc/SparcInstrFormats.td'>llvm/lib/Target/Sparc/SparcInstrFormats.td</a> — instruction format classes</li>
<li><strong>LLVM assembly emission / encodings:</strong> <a href='https://github.com/llvm/llvm-project/blob/8bd1f7f0e77138b8a5a310dd1d74e74510aa32a3/llvm/lib/Target/Sparc/SparcInstrInfo.td'>llvm/lib/Target/Sparc/SparcInstrInfo.td</a> — instruction definitions</li>
</ul>
<ul>
<li><strong>QEMU reference decoder:</strong> <a href='https://gitlab.com/qemu-project/qemu/-/blob/master/target/sparc/translate.c'>target/sparc/translate.c</a> — QEMU SPARC32 TCG translator</li>
<li><strong>QEMU reference decoder:</strong> <a href='https://gitlab.com/qemu-project/qemu/-/blob/master/target/sparc/translate.h'>target/sparc/translate.h</a> — SPARC translation header (SPARC64 shares target/sparc via CONFIG_SPARC64 — no separate target/sparc64 in QEMU master)</li>
</ul>
<p><strong>GNU vs LLVM:</strong> GNU and LLVM agree on the V9 form classes (SPARC Architecture Manual). GNU's tables are the sparc_opcode_* arrays; LLVM's are TableGen format classes.</p>

<h3>AVR (8-bit, ATmega/ATtiny — QEMU catalog)</h3>

<ul>
<li><strong>objdump disassembler:</strong> <a href='https://sourceware.org/git/?p=binutils-gdb.git;a=blob;f=opcodes/avr-dis.c;hb=binutils-2_47'>opcodes/avr-dis.c</a> — disassembler core</li>
<li><strong>assembly generation (gas/BFD):</strong> <a href='https://sourceware.org/git/?p=binutils-gdb.git;a=blob;f=gas/config/tc-avr.c;hb=binutils-2_47'>gas/config/tc-avr.c</a> — gas AVR assembler backend</li>
<li><strong>assembly generation (gas/BFD):</strong> <a href='https://sourceware.org/git/?p=binutils-gdb.git;a=blob;f=include/opcode/avr.h;hb=binutils-2_47'>include/opcode/avr.h</a> — opcode enums/macros</li>
</ul>
<ul>
<li><strong>LLVM disassembler:</strong> <a href='https://github.com/llvm/llvm-project/blob/8bd1f7f0e77138b8a5a310dd1d74e74510aa32a3/llvm/lib/Target/AVR/Disassembler/AVRDisassembler.cpp'>llvm/lib/Target/AVR/Disassembler/AVRDisassembler.cpp</a> — MC disassembler entry (new backend)</li>
<li><strong>LLVM assembly emission / encodings:</strong> <a href='https://github.com/llvm/llvm-project/blob/8bd1f7f0e77138b8a5a310dd1d74e74510aa32a3/llvm/lib/Target/AVR/MCTargetDesc/AVRMCCodeEmitter.cpp'>llvm/lib/Target/AVR/MCTargetDesc/AVRMCCodeEmitter.cpp</a> — MC layer</li>
<li><strong>LLVM assembly emission / encodings:</strong> <a href='https://github.com/llvm/llvm-project/blob/8bd1f7f0e77138b8a5a310dd1d74e74510aa32a3/llvm/lib/Target/AVR/AsmParser/AVRAsmParser.cpp'>llvm/lib/Target/AVR/AsmParser/AVRAsmParser.cpp</a> — assembly parsing</li>
<li><strong>LLVM assembly emission / encodings:</strong> <a href='https://github.com/llvm/llvm-project/blob/8bd1f7f0e77138b8a5a310dd1d74e74510aa32a3/llvm/lib/Target/AVR/AVRInstrFormats.td'>llvm/lib/Target/AVR/AVRInstrFormats.td</a> — AVRInst16 bits<16> Inst (L27), AVRInst32 bits<32> Inst (L35) — 16- and 32-bit instruction classes</li>
<li><strong>LLVM assembly emission / encodings:</strong> <a href='https://github.com/llvm/llvm-project/blob/8bd1f7f0e77138b8a5a310dd1d74e74510aa32a3/llvm/lib/Target/AVR/AVRInstrInfo.td'>llvm/lib/Target/AVR/AVRInstrInfo.td</a> — instruction definitions</li>
</ul>
<ul>
<li><strong>QEMU reference decoder:</strong> <a href='https://gitlab.com/qemu-project/qemu/-/blob/master/target/avr/translate.c'>target/avr/translate.c</a> — QEMU AVR TCG translator</li>
<li><strong>QEMU reference decoder:</strong> <a href='https://gitlab.com/qemu-project/qemu/-/blob/master/target/avr/disas.c'>target/avr/disas.c</a> — QEMU AVR disassembler glue</li>
</ul>
<p><strong>GNU vs LLVM:</strong> GNU avr-dis.c decodes 16/32-bit AVR words; the new LLVM AVR backend mirrors the same instruction classes (AVRInst16/AVRInst32).</p>

<h3>m68k / ColdFire (QEMU catalog)</h3>

<ul>
<li><strong>objdump disassembler:</strong> <a href='https://sourceware.org/git/?p=binutils-gdb.git;a=blob;f=opcodes/m68k-dis.c;hb=binutils-2_47'>opcodes/m68k-dis.c</a> — disassembler core</li>
<li><strong>objdump disassembler:</strong> <a href='https://sourceware.org/git/?p=binutils-gdb.git;a=blob;f=opcodes/m68k-opc.c;hb=binutils-2_47'>opcodes/m68k-opc.c</a> — opcode table: m68k_opcodes[] (L35)</li>
<li><strong>assembly generation (gas/BFD):</strong> <a href='https://sourceware.org/git/?p=binutils-gdb.git;a=blob;f=gas/config/tc-m68k.c;hb=binutils-2_47'>gas/config/tc-m68k.c</a> — gas m68k assembler backend</li>
<li><strong>assembly generation (gas/BFD):</strong> <a href='https://sourceware.org/git/?p=binutils-gdb.git;a=blob;f=include/opcode/m68k.h;hb=binutils-2_47'>include/opcode/m68k.h</a> — opcode enums</li>
</ul>
<ul>
<li><strong>LLVM disassembler:</strong> <a href='https://github.com/llvm/llvm-project/blob/8bd1f7f0e77138b8a5a310dd1d74e74510aa32a3/llvm/lib/Target/M68k/Disassembler/M68kDisassembler.cpp'>llvm/lib/Target/M68k/Disassembler/M68kDisassembler.cpp</a> — MC disassembler entry</li>
<li><strong>LLVM assembly emission / encodings:</strong> <a href='https://github.com/llvm/llvm-project/blob/8bd1f7f0e77138b8a5a310dd1d74e74510aa32a3/llvm/lib/Target/M68k/MCTargetDesc/M68kMCCodeEmitter.cpp'>llvm/lib/Target/M68k/MCTargetDesc/M68kMCCodeEmitter.cpp</a> — MC layer</li>
<li><strong>LLVM assembly emission / encodings:</strong> <a href='https://github.com/llvm/llvm-project/blob/8bd1f7f0e77138b8a5a310dd1d74e74510aa32a3/llvm/lib/Target/M68k/AsmParser/M68kAsmParser.cpp'>llvm/lib/Target/M68k/AsmParser/M68kAsmParser.cpp</a> — assembly parsing</li>
<li><strong>LLVM assembly emission / encodings:</strong> <a href='https://github.com/llvm/llvm-project/blob/8bd1f7f0e77138b8a5a310dd1d74e74510aa32a3/llvm/lib/Target/M68k/M68kInstrFormats.td'>llvm/lib/Target/M68k/M68kInstrFormats.td</a> — MxEnc* format classes (M68k encoding formats)</li>
<li><strong>LLVM assembly emission / encodings:</strong> <a href='https://github.com/llvm/llvm-project/blob/8bd1f7f0e77138b8a5a310dd1d74e74510aa32a3/llvm/lib/Target/M68k/M68kInstrInfo.td'>llvm/lib/Target/M68k/M68kInstrInfo.td</a> — instruction definitions</li>
</ul>
<ul>
<li><strong>QEMU reference decoder:</strong> <a href='https://gitlab.com/qemu-project/qemu/-/blob/master/target/m68k/translate.c'>target/m68k/translate.c</a> — QEMU m68k TCG translator</li>
</ul>
<p><strong>GNU vs LLVM:</strong> GNU m68k-opc.c and LLVM M68kInstrFormats.td mirror the same 16-bit-word + extension-word frame (Motorola/Motorola-family manuals).</p>

<h3>OpenRISC 1000 (QEMU catalog)</h3>

<ul>
<li><strong>objdump disassembler:</strong> <a href='https://sourceware.org/git/?p=binutils-gdb.git;a=blob;f=opcodes/or1k-dis.c;hb=binutils-2_47'>opcodes/or1k-dis.c</a> — disassembler core</li>
<li><strong>objdump disassembler:</strong> <a href='https://sourceware.org/git/?p=binutils-gdb.git;a=blob;f=opcodes/or1k-opc.c;hb=binutils-2_47'>opcodes/or1k-opc.c</a> — opcode table</li>
<li><strong>objdump disassembler:</strong> <a href='https://sourceware.org/git/?p=binutils-gdb.git;a=blob;f=opcodes/or1k-opc.h;hb=binutils-2_47'>opcodes/or1k-opc.h</a> — enum cgen_insn_type (L47) + opcode macros</li>
<li><strong>objdump disassembler:</strong> <a href='https://sourceware.org/git/?p=binutils-gdb.git;a=blob;f=opcodes/or1k-desc.c;hb=binutils-2_47'>opcodes/or1k-desc.c</a> — generated CGEN instruction descriptors</li>
<li><strong>objdump disassembler:</strong> <a href='https://sourceware.org/git/?p=binutils-gdb.git;a=blob;f=opcodes/or1k-desc.h;hb=binutils-2_47'>opcodes/or1k-desc.h</a> — CGEN descriptor header</li>
<li><strong>assembly generation (gas/BFD):</strong> <a href='https://sourceware.org/git/?p=binutils-gdb.git;a=blob;f=gas/config/tc-or1k.c;hb=binutils-2_47'>gas/config/tc-or1k.c</a> — gas OpenRISC assembler backend</li>
<li><strong>assembly generation (gas/BFD):</strong> <a href='https://sourceware.org/git/?p=binutils-gdb.git;a=blob;f=opcodes/or1k-asm.c;hb=binutils-2_47'>opcodes/or1k-asm.c</a> — generated asm support</li>
</ul>
<p><strong>LLVM:</strong> <em>no target at the pinned ref — honest gap</em></p>
<ul>
<li><strong>QEMU reference decoder:</strong> <a href='https://gitlab.com/qemu-project/qemu/-/blob/master/target/or1k/translate.c'>target/or1k/translate.c</a> — QEMU OpenRISC TCG translator (target renamed openrisc→or1k in QEMU master)</li>
<li><strong>QEMU reference decoder:</strong> <a href='https://gitlab.com/qemu-project/qemu/-/blob/master/target/or1k/disas.c'>target/or1k/disas.c</a> — QEMU OpenRISC disassembler glue</li>
<li><strong>QEMU reference decoder:</strong> <a href='https://gitlab.com/qemu-project/qemu/-/blob/master/target/or1k/insns.decode'>target/or1k/insns.decode</a> — OpenRISC decode spec (decodetree)</li>
</ul>
<p><strong>Gap:</strong> No LLVM OpenRISC backend at llvmorg-23.1.8 (no llvm/lib/Target/OpenRISC). QEMU target/openrisc/ is the open reference decoder.</p>
<p><strong>GNU vs LLVM:</strong> GNU is the only major toolchain here; QEMU provides the reference decode.</p>

<h3>Renesas RX (QEMU catalog)</h3>

<ul>
<li><strong>objdump disassembler:</strong> <a href='https://sourceware.org/git/?p=binutils-gdb.git;a=blob;f=opcodes/rx-dis.c;hb=binutils-2_47'>opcodes/rx-dis.c</a> — disassembler core</li>
<li><strong>objdump disassembler:</strong> <a href='https://sourceware.org/git/?p=binutils-gdb.git;a=blob;f=opcodes/rx-decode.c;hb=binutils-2_47'>opcodes/rx-decode.c</a> — decode tables</li>
<li><strong>objdump disassembler:</strong> <a href='https://sourceware.org/git/?p=binutils-gdb.git;a=blob;f=opcodes/rx-decode.opc;hb=binutils-2_47'>opcodes/rx-decode.opc</a> — opcode table source</li>
<li><strong>assembly generation (gas/BFD):</strong> <a href='https://sourceware.org/git/?p=binutils-gdb.git;a=blob;f=gas/config/tc-rx.c;hb=binutils-2_47'>gas/config/tc-rx.c</a> — gas RX assembler backend</li>
<li><strong>assembly generation (gas/BFD):</strong> <a href='https://sourceware.org/git/?p=binutils-gdb.git;a=blob;f=include/opcode/rx.h;hb=binutils-2_47'>include/opcode/rx.h</a> — opcode enums</li>
</ul>
<p><strong>LLVM:</strong> <em>no target at the pinned ref — honest gap</em></p>
<ul>
<li><strong>QEMU reference decoder:</strong> <a href='https://gitlab.com/qemu-project/qemu/-/blob/master/target/rx/translate.c'>target/rx/translate.c</a> — QEMU RX TCG translator</li>
<li><strong>QEMU reference decoder:</strong> <a href='https://gitlab.com/qemu-project/qemu/-/blob/master/target/rx/disas.c'>target/rx/disas.c</a> — QEMU RX disassembler glue</li>
</ul>
<p><strong>Gap:</strong> No LLVM RX backend at llvmorg-23.1.8. QEMU target/rx/ is the open reference decoder.</p>
<p><strong>GNU vs LLVM:</strong> GNU is the only major toolchain here; QEMU provides the reference decode.</p>

<h3>Xtensa (QEMU catalog; ESP32-class)</h3>

<ul>
<li><strong>objdump disassembler:</strong> <a href='https://sourceware.org/git/?p=binutils-gdb.git;a=blob;f=opcodes/xtensa-dis.c;hb=binutils-2_47'>opcodes/xtensa-dis.c</a> — disassembler core — fully data-driven from the .ISA description</li>
<li><strong>objdump disassembler:</strong> <a href='https://sourceware.org/git/?p=binutils-gdb.git;a=blob;f=include/xtensa-isa.h;hb=binutils-2_47'>include/xtensa-isa.h</a> — public ISA API</li>
<li><strong>objdump disassembler:</strong> <a href='https://sourceware.org/git/?p=binutils-gdb.git;a=blob;f=include/xtensa-isa-internal.h;hb=binutils-2_47'>include/xtensa-isa-internal.h</a> — internal ISA structures</li>
<li><strong>objdump disassembler:</strong> <a href='https://sourceware.org/git/?p=binutils-gdb.git;a=blob;f=include/xtensa-config.h;hb=binutils-2_47'>include/xtensa-config.h</a> — processor config</li>
<li><strong>objdump disassembler:</strong> <a href='https://sourceware.org/git/?p=binutils-gdb.git;a=blob;f=include/xtensa-dynconfig.h;hb=binutils-2_47'>include/xtensa-dynconfig.h</a> — dynamic config</li>
<li><strong>assembly generation (gas/BFD):</strong> <a href='https://sourceware.org/git/?p=binutils-gdb.git;a=blob;f=gas/config/tc-xtensa.c;hb=binutils-2_47'>gas/config/tc-xtensa.c</a> — gas Xtensa assembler backend</li>
<li><strong>assembly generation (gas/BFD):</strong> <a href='https://sourceware.org/git/?p=binutils-gdb.git;a=blob;f=gas/config/xtensa-relax.c;hb=binutils-2_47'>gas/config/xtensa-relax.c</a> — linker relaxation</li>
<li><strong>assembly generation (gas/BFD):</strong> <a href='https://sourceware.org/git/?p=binutils-gdb.git;a=blob;f=gas/config/xtensa-istack.h;hb=binutils-2_47'>gas/config/xtensa-istack.h</a> — instruction stack helpers</li>
</ul>
<ul>
<li><strong>LLVM disassembler:</strong> <a href='https://github.com/llvm/llvm-project/blob/8bd1f7f0e77138b8a5a310dd1d74e74510aa32a3/llvm/lib/Target/Xtensa/Disassembler/XtensaDisassembler.cpp'>llvm/lib/Target/Xtensa/Disassembler/XtensaDisassembler.cpp</a> — MC disassembler entry (new backend)</li>
<li><strong>LLVM assembly emission / encodings:</strong> <a href='https://github.com/llvm/llvm-project/blob/8bd1f7f0e77138b8a5a310dd1d74e74510aa32a3/llvm/lib/Target/Xtensa/AsmParser/XtensaAsmParser.cpp'>llvm/lib/Target/Xtensa/AsmParser/XtensaAsmParser.cpp</a> — assembly parsing</li>
<li><strong>LLVM assembly emission / encodings:</strong> <a href='https://github.com/llvm/llvm-project/blob/8bd1f7f0e77138b8a5a310dd1d74e74510aa32a3/llvm/lib/Target/Xtensa/XtensaAsmPrinter.cpp'>llvm/lib/Target/Xtensa/XtensaAsmPrinter.cpp</a> — assembly emission</li>
<li><strong>LLVM assembly emission / encodings:</strong> <a href='https://github.com/llvm/llvm-project/blob/8bd1f7f0e77138b8a5a310dd1d74e74510aa32a3/llvm/lib/Target/Xtensa/XtensaInstrFormats.td'>llvm/lib/Target/Xtensa/XtensaInstrFormats.td</a> — XtensaInst24 bits<24> Inst (L32), RRR_Inst<bits<4> op0,...> (L43)</li>
<li><strong>LLVM assembly emission / encodings:</strong> <a href='https://github.com/llvm/llvm-project/blob/8bd1f7f0e77138b8a5a310dd1d74e74510aa32a3/llvm/lib/Target/Xtensa/XtensaInstrInfo.td'>llvm/lib/Target/Xtensa/XtensaInstrInfo.td</a> — instruction definitions</li>
</ul>
<ul>
<li><strong>QEMU reference decoder:</strong> <a href='https://gitlab.com/qemu-project/qemu/-/blob/master/target/xtensa/translate.c'>target/xtensa/translate.c</a> — QEMU Xtensa TCG translator</li>
<li><strong>QEMU reference decoder:</strong> <a href='https://gitlab.com/qemu-project/qemu/-/blob/master/target/xtensa/xtensa-isa.c'>target/xtensa/xtensa-isa.c</a> — QEMU Xtensa data-driven ISA description</li>
</ul>
<p><strong>Gap:</strong> No QEMU 'xtensa' system target directory was listed in the 13-qemu-inventory target list — ch. 13 records Xtensa via the QEMU catalog; LLVM has a new Xtensa backend at llvmorg-23.1.8.</p>
<p><strong>GNU vs LLVM:</strong> GNU Xtensa is data-driven from .ISA files; LLVM's new backend hard-codes formats in TableGen (XtensaInst24 etc.).</p>

<h3>SuperH SH4 (QEMU catalog)</h3>

<ul>
<li><strong>objdump disassembler:</strong> <a href='https://sourceware.org/git/?p=binutils-gdb.git;a=blob;f=opcodes/sh-dis.c;hb=binutils-2_47'>opcodes/sh-dis.c</a> — disassembler core</li>
<li><strong>objdump disassembler:</strong> <a href='https://sourceware.org/git/?p=binutils-gdb.git;a=blob;f=opcodes/sh-opc.h;hb=binutils-2_47'>opcodes/sh-opc.h</a> — opcode enums (L27, L103, L199)</li>
<li><strong>assembly generation (gas/BFD):</strong> <a href='https://sourceware.org/git/?p=binutils-gdb.git;a=blob;f=gas/config/tc-sh.c;hb=binutils-2_47'>gas/config/tc-sh.c</a> — gas SH assembler backend</li>
</ul>
<p><strong>LLVM:</strong> <em>no target at the pinned ref — honest gap</em></p>
<ul>
<li><strong>QEMU reference decoder:</strong> <a href='https://gitlab.com/qemu-project/qemu/-/blob/master/target/sh4/translate.c'>target/sh4/translate.c</a> — QEMU SH4 TCG translator</li>
</ul>
<p><strong>Gap:</strong> No LLVM SH backend at llvmorg-23.1.8. QEMU target/sh4/ is the open reference decoder.</p>
<p><strong>GNU vs LLVM:</strong> GNU is the only major toolchain here; QEMU provides the reference decode.</p>

<h3>PA-RISC HPPA (QEMU catalog)</h3>

<ul>
<li><strong>objdump disassembler:</strong> <a href='https://sourceware.org/git/?p=binutils-gdb.git;a=blob;f=opcodes/hppa-dis.c;hb=binutils-2_47'>opcodes/hppa-dis.c</a> — disassembler core</li>
<li><strong>objdump disassembler:</strong> <a href='https://sourceware.org/git/?p=binutils-gdb.git;a=blob;f=include/opcode/hppa.h;hb=binutils-2_47'>include/opcode/hppa.h</a> — struct pa_opcode (L40)</li>
<li><strong>assembly generation (gas/BFD):</strong> <a href='https://sourceware.org/git/?p=binutils-gdb.git;a=blob;f=gas/config/tc-hppa.c;hb=binutils-2_47'>gas/config/tc-hppa.c</a> — gas HPPA assembler backend</li>
</ul>
<p><strong>LLVM:</strong> <em>no target at the pinned ref — honest gap</em></p>
<ul>
<li><strong>QEMU reference decoder:</strong> <a href='https://gitlab.com/qemu-project/qemu/-/blob/master/target/hppa/translate.c'>target/hppa/translate.c</a> — QEMU HPPA TCG translator</li>
</ul>
<p><strong>Gap:</strong> No LLVM HPPA backend at llvmorg-23.1.8. QEMU target/hppa/ is the open reference decoder.</p>
<p><strong>GNU vs LLVM:</strong> GNU is the only major toolchain here; QEMU provides the reference decode.</p>

<h3>Alpha (QEMU catalog)</h3>

<ul>
<li><strong>objdump disassembler:</strong> <a href='https://sourceware.org/git/?p=binutils-gdb.git;a=blob;f=opcodes/alpha-dis.c;hb=binutils-2_47'>opcodes/alpha-dis.c</a> — disassembler core</li>
<li><strong>objdump disassembler:</strong> <a href='https://sourceware.org/git/?p=binutils-gdb.git;a=blob;f=opcodes/alpha-opc.c;hb=binutils-2_47'>opcodes/alpha-opc.c</a> — opcode table</li>
<li><strong>objdump disassembler:</strong> <a href='https://sourceware.org/git/?p=binutils-gdb.git;a=blob;f=include/opcode/alpha.h;hb=binutils-2_47'>include/opcode/alpha.h</a> — struct alpha_opcode (L28)</li>
<li><strong>assembly generation (gas/BFD):</strong> <a href='https://sourceware.org/git/?p=binutils-gdb.git;a=blob;f=gas/config/tc-alpha.c;hb=binutils-2_47'>gas/config/tc-alpha.c</a> — gas Alpha assembler backend</li>
</ul>
<p><strong>LLVM:</strong> <em>no target at the pinned ref — honest gap</em></p>
<ul>
<li><strong>QEMU reference decoder:</strong> <a href='https://gitlab.com/qemu-project/qemu/-/blob/master/target/alpha/translate.c'>target/alpha/translate.c</a> — QEMU Alpha TCG translator</li>
</ul>
<p><strong>Gap:</strong> No LLVM Alpha backend at llvmorg-23.1.8. QEMU target/alpha/ is the open reference decoder.</p>
<p><strong>GNU vs LLVM:</strong> GNU is the only major toolchain here; QEMU provides the reference decode.</p>

<h3>Xilinx/MicroBlaze (QEMU catalog)</h3>

<ul>
<li><strong>objdump disassembler:</strong> <a href='https://sourceware.org/git/?p=binutils-gdb.git;a=blob;f=opcodes/microblaze-dis.c;hb=binutils-2_47'>opcodes/microblaze-dis.c</a> — disassembler core</li>
<li><strong>objdump disassembler:</strong> <a href='https://sourceware.org/git/?p=binutils-gdb.git;a=blob;f=opcodes/microblaze-dis.h;hb=binutils-2_47'>opcodes/microblaze-dis.h</a> — disassembler header</li>
<li><strong>objdump disassembler:</strong> <a href='https://sourceware.org/git/?p=binutils-gdb.git;a=blob;f=opcodes/microblaze-opc.h;hb=binutils-2_47'>opcodes/microblaze-opc.h</a> — opcode masks: opcode_mask (L124)</li>
<li><strong>objdump disassembler:</strong> <a href='https://sourceware.org/git/?p=binutils-gdb.git;a=blob;f=opcodes/microblaze-opcm.h;hb=binutils-2_47'>opcodes/microblaze-opcm.h</a> — generated opcode macros</li>
<li><strong>assembly generation (gas/BFD):</strong> <a href='https://sourceware.org/git/?p=binutils-gdb.git;a=blob;f=gas/config/tc-microblaze.c;hb=binutils-2_47'>gas/config/tc-microblaze.c</a> — gas MicroBlaze assembler backend</li>
</ul>
<p><strong>LLVM:</strong> <em>no target at the pinned ref — honest gap</em></p>
<ul>
<li><strong>QEMU reference decoder:</strong> <a href='https://gitlab.com/qemu-project/qemu/-/blob/master/target/microblaze/translate.c'>target/microblaze/translate.c</a> — QEMU MicroBlaze TCG translator</li>
<li><strong>QEMU reference decoder:</strong> <a href='https://gitlab.com/qemu-project/qemu/-/blob/master/target/microblaze/insns.decode'>target/microblaze/insns.decode</a> — MicroBlaze decode spec (decodetree)</li>
</ul>
<p><strong>Gap:</strong> No LLVM MicroBlaze backend at llvmorg-23.1.8. QEMU target/microblaze/ is the open reference decoder.</p>
<p><strong>GNU vs LLVM:</strong> GNU is the only major toolchain here; QEMU provides the reference decode.</p>

<h3>Infineon TriCore (QEMU catalog)</h3>

<p><strong>GNU Binutils:</strong> <em>no target at the pinned ref — honest gap</em> (No GNU Binutils or LLVM TriCore support at the pinned refs. QEMU target/tricore/ is the only open reference decoder; vendor toolchain (Tasking/HighTec) is proprietary.)</p>
<p><strong>LLVM:</strong> <em>no target at the pinned ref — honest gap</em></p>
<ul>
<li><strong>QEMU reference decoder:</strong> <a href='https://gitlab.com/qemu-project/qemu/-/blob/master/target/tricore/translate.c'>target/tricore/translate.c</a> — QEMU TriCore TCG translator</li>
</ul>
<p><strong>Gap:</strong> No GNU Binutils or LLVM TriCore support at the pinned refs. QEMU target/tricore/ is the only open reference decoder; vendor toolchain (Tasking/HighTec) is proprietary.</p>
<p><strong>GNU vs LLVM:</strong> QEMU-only coverage.</p>

<h3>NVIDIA (PTX + SASS)</h3>

<p><strong>GNU Binutils:</strong> <em>no target at the pinned ref — honest gap</em> (No GNU Binutils/LLVM machine-code disassembler for SASS (proprietary nvdisasm/cuobjdump). PTX is source-level; LLVM NVPTX emits PTX text. Gap recorded honestly per directive.)</p>
<ul>
<li><strong>LLVM assembly emission / encodings:</strong> <a href='https://github.com/llvm/llvm-project/blob/8bd1f7f0e77138b8a5a310dd1d74e74510aa32a3/llvm/lib/Target/NVPTX/MCTargetDesc/NVPTXMCTargetDesc.cpp'>llvm/lib/Target/NVPTX/MCTargetDesc/NVPTXMCTargetDesc.cpp</a> — NVPTX MCTargetDesc (PTX emission, not machine-code encoding: NVPTXInstPrinter.cpp, NVPTXMCTargetDesc.cpp, NVPTXTargetStreamer.cpp)</li>
</ul>
<p><strong>Gap:</strong> No GNU Binutils/LLVM machine-code disassembler for SASS (proprietary nvdisasm/cuobjdump). PTX is source-level; LLVM NVPTX emits PTX text. Gap recorded honestly per directive.</p>
<p><strong>GNU vs LLVM:</strong> N/A — proprietary vendor tools only.</p>

<h3>AMD GPU (GCN / RDNA / CDNA)</h3>

<p><strong>GNU Binutils:</strong> <em>no target at the pinned ref — honest gap</em></p>
<ul>
<li><strong>LLVM disassembler:</strong> <a href='https://github.com/llvm/llvm-project/blob/8bd1f7f0e77138b8a5a310dd1d74e74510aa32a3/llvm/lib/Target/AMDGPU/Disassembler/AMDGPUDisassembler.cpp'>llvm/lib/Target/AMDGPU/Disassembler/AMDGPUDisassembler.cpp</a> — MC disassembler entry</li>
<li><strong>LLVM disassembler:</strong> <a href='https://github.com/llvm/llvm-project/blob/8bd1f7f0e77138b8a5a310dd1d74e74510aa32a3/llvm/lib/Target/AMDGPU/SIInstrFormats.td'>llvm/lib/Target/AMDGPU/SIInstrFormats.td</a> — Enc32/Enc64 encoding classes (L295-300)</li>
<li><strong>LLVM disassembler:</strong> <a href='https://github.com/llvm/llvm-project/blob/8bd1f7f0e77138b8a5a310dd1d74e74510aa32a3/llvm/lib/Target/AMDGPU/SOPInstructions.td'>llvm/lib/Target/AMDGPU/SOPInstructions.td</a> — scalar op instructions</li>
<li><strong>LLVM disassembler:</strong> <a href='https://github.com/llvm/llvm-project/blob/8bd1f7f0e77138b8a5a310dd1d74e74510aa32a3/llvm/lib/Target/AMDGPU/VOP1Instructions.td'>llvm/lib/Target/AMDGPU/VOP1Instructions.td</a> — VALU 1-src instructions</li>
<li><strong>LLVM disassembler:</strong> <a href='https://github.com/llvm/llvm-project/blob/8bd1f7f0e77138b8a5a310dd1d74e74510aa32a3/llvm/lib/Target/AMDGPU/VOP2Instructions.td'>llvm/lib/Target/AMDGPU/VOP2Instructions.td</a> — VALU 2-src instructions</li>
<li><strong>LLVM disassembler:</strong> <a href='https://github.com/llvm/llvm-project/blob/8bd1f7f0e77138b8a5a310dd1d74e74510aa32a3/llvm/lib/Target/AMDGPU/VOP3Instructions.td'>llvm/lib/Target/AMDGPU/VOP3Instructions.td</a> — VALU 3-src instructions</li>
<li><strong>LLVM disassembler:</strong> <a href='https://github.com/llvm/llvm-project/blob/8bd1f7f0e77138b8a5a310dd1d74e74510aa32a3/llvm/lib/Target/AMDGPU/BUFInstructions.td'>llvm/lib/Target/AMDGPU/BUFInstructions.td</a> — buffer instructions</li>
<li><strong>LLVM disassembler:</strong> <a href='https://github.com/llvm/llvm-project/blob/8bd1f7f0e77138b8a5a310dd1d74e74510aa32a3/llvm/lib/Target/AMDGPU/DSInstructions.td'>llvm/lib/Target/AMDGPU/DSInstructions.td</a> — DS ( LDS/GDS ) instructions</li>
<li><strong>LLVM disassembler:</strong> <a href='https://github.com/llvm/llvm-project/blob/8bd1f7f0e77138b8a5a310dd1d74e74510aa32a3/llvm/lib/Target/AMDGPU/FLATInstructions.td'>llvm/lib/Target/AMDGPU/FLATInstructions.td</a> — flat instructions</li>
<li><strong>LLVM disassembler:</strong> <a href='https://github.com/llvm/llvm-project/blob/8bd1f7f0e77138b8a5a310dd1d74e74510aa32a3/llvm/lib/Target/AMDGPU/MIMGInstructions.td'>llvm/lib/Target/AMDGPU/MIMGInstructions.td</a> — image (MIMG) instructions</li>
<li><strong>LLVM assembly emission / encodings:</strong> <a href='https://github.com/llvm/llvm-project/blob/8bd1f7f0e77138b8a5a310dd1d74e74510aa32a3/llvm/lib/Target/AMDGPU/MCTargetDesc/AMDGPUMCCodeEmitter.cpp'>llvm/lib/Target/AMDGPU/MCTargetDesc/AMDGPUMCCodeEmitter.cpp</a> — MC layer</li>
<li><strong>LLVM assembly emission / encodings:</strong> <a href='https://github.com/llvm/llvm-project/blob/8bd1f7f0e77138b8a5a310dd1d74e74510aa32a3/llvm/lib/Target/AMDGPU/AsmParser/AMDGPUAsmParser.cpp'>llvm/lib/Target/AMDGPU/AsmParser/AMDGPUAsmParser.cpp</a> — assembly parsing</li>
<li><strong>LLVM assembly emission / encodings:</strong> <a href='https://github.com/llvm/llvm-project/blob/8bd1f7f0e77138b8a5a310dd1d74e74510aa32a3/llvm/lib/Target/AMDGPU/SIInstrInfo.td'>llvm/lib/Target/AMDGPU/SIInstrInfo.td</a> — instruction definitions</li>
</ul>
<p><strong>GNU vs LLVM:</strong> LLVM AMDGPU is the primary open-source encoder/decoder; AMD's GPU-Open ISA XML is the vendor reference. GNU Binutils has no AMD GPU target.</p>

<h3>Intel GPU (Xe / vISA / SPIR-V)</h3>

<p><strong>GNU Binutils:</strong> <em>no target at the pinned ref — honest gap</em> (Intel Xe machine ISA (vISA) is proprietary (IGC). SPIR-V is a container IR, not machine code; LLVM SPIRV target is MCTargetDesc-only. Gap recorded honestly per directive.)</p>
<ul>
<li><strong>LLVM disassembler:</strong> <a href='https://github.com/llvm/llvm-project/blob/8bd1f7f0e77138b8a5a310dd1d74e74510aa32a3/llvm/lib/Target/SPIRV/MCTargetDesc/SPIRVMCCodeEmitter.cpp'>llvm/lib/Target/SPIRV/MCTargetDesc/SPIRVMCCodeEmitter.cpp</a> — SPIR-V MC layer (container IR, not machine opcodes)</li>
<li><strong>LLVM disassembler:</strong> <a href='https://github.com/llvm/llvm-project/blob/8bd1f7f0e77138b8a5a310dd1d74e74510aa32a3/llvm/lib/Target/SPIRV/MCTargetDesc/SPIRVInstPrinter.cpp'>llvm/lib/Target/SPIRV/MCTargetDesc/SPIRVInstPrinter.cpp</a> — SPIR-V instruction printer</li>
<li><strong>LLVM assembly emission / encodings:</strong> <a href='https://github.com/llvm/llvm-project/blob/8bd1f7f0e77138b8a5a310dd1d74e74510aa32a3/llvm/lib/Target/SPIRV/MCTargetDesc/SPIRVMCTargetDesc.cpp'>llvm/lib/Target/SPIRV/MCTargetDesc/SPIRVMCTargetDesc.cpp</a> — SPIR-V target desc</li>
</ul>
<p><strong>Gap:</strong> Intel Xe machine ISA (vISA) is proprietary (IGC). SPIR-V is a container IR, not machine code; LLVM SPIRV target is MCTargetDesc-only. Gap recorded honestly per directive.</p>
<p><strong>GNU vs LLVM:</strong> N/A — proprietary vendor tools; SPIR-V container documented by Khronos.</p>

<h3>Apple GPU / Metal + Apple Neural Engine + Arm Mali/ETHOS</h3>

<p><strong>GNU Binutils:</strong> <em>no target at the pinned ref — honest gap</em> (No open objdump/LLVM machine-code path for Apple GPU/Metal, Arm Mali, or Ethos-U at the pinned refs. Gaps recorded honestly per directive.)</p>
<p><strong>LLVM:</strong> <em>no target at the pinned ref — honest gap</em></p>
<p><strong>Gap:</strong> No open objdump/LLVM machine-code path for Apple GPU/Metal, Arm Mali, or Ethos-U at the pinned refs. Gaps recorded honestly per directive.</p>
<p><strong>GNU vs LLVM:</strong> N/A — proprietary vendor tools.</p>

<h3>ASIC / NPU families (Hexagon, TPU, Neuron, Ascend, Gaudi, Tenstorrent, ANE, RKNPU, XDNA, Intel NPU)</h3>

<p><strong>GNU Binutils:</strong> <em>no target at the pinned ref — honest gap</em> (Only Qualcomm Hexagon has an open LLVM backend (Disassembler + AsmParser + MCTargetDesc) at llvmorg-23.1.8. All other ASIC/NPU families are honest gaps — vendor docs / QEMU targets are the closest open references.)</p>
<ul>
<li><strong>LLVM disassembler:</strong> <a href='https://github.com/llvm/llvm-project/blob/8bd1f7f0e77138b8a5a310dd1d74e74510aa32a3/llvm/lib/Target/Hexagon/Disassembler/HexagonDisassembler.cpp'>llvm/lib/Target/Hexagon/Disassembler/HexagonDisassembler.cpp</a> — Hexagon MC disassembler entry</li>
<li><strong>LLVM disassembler:</strong> <a href='https://github.com/llvm/llvm-project/blob/8bd1f7f0e77138b8a5a310dd1d74e74510aa32a3/llvm/lib/Target/Hexagon/HexagonDepInstrFormats.td'>llvm/lib/Target/Hexagon/HexagonDepInstrFormats.td</a> — Hexagon packet encoding classes (Enc_01d3d0 etc.)</li>
<li><strong>LLVM assembly emission / encodings:</strong> <a href='https://github.com/llvm/llvm-project/blob/8bd1f7f0e77138b8a5a310dd1d74e74510aa32a3/llvm/lib/Target/Hexagon/MCTargetDesc/HexagonMCCodeEmitter.cpp'>llvm/lib/Target/Hexagon/MCTargetDesc/HexagonMCCodeEmitter.cpp</a> — Hexagon MC layer</li>
<li><strong>LLVM assembly emission / encodings:</strong> <a href='https://github.com/llvm/llvm-project/blob/8bd1f7f0e77138b8a5a310dd1d74e74510aa32a3/llvm/lib/Target/Hexagon/AsmParser/HexagonAsmParser.cpp'>llvm/lib/Target/Hexagon/AsmParser/HexagonAsmParser.cpp</a> — Hexagon assembly parsing</li>
</ul>
<ul>
<li><strong>QEMU reference decoder:</strong> <a href='https://gitlab.com/qemu-project/qemu/-/blob/master/target/hexagon/translate.c'>target/hexagon/translate.c</a> — QEMU Hexagon TCG translator</li>
<li><strong>QEMU reference decoder:</strong> <a href='https://gitlab.com/qemu-project/qemu/-/blob/master/target/hexagon/printinsn.c'>target/hexagon/printinsn.c</a> — QEMU Hexagon instruction printer / disassembly glue</li>
</ul>
<p><strong>Gap:</strong> Only Qualcomm Hexagon has an open LLVM backend (Disassembler + AsmParser + MCTargetDesc) at llvmorg-23.1.8. All other ASIC/NPU families are honest gaps — vendor docs / QEMU targets are the closest open references.</p>
<p><strong>GNU vs LLVM:</strong> Hexagon: LLVM is the only open machine-code path. Other ASIC/NPU: no open path.</p>

<h3>SPIR-V (container IR)</h3>

<p><strong>GNU Binutils:</strong> <em>no target at the pinned ref — honest gap</em> (SPIR-V is a container IR, not a machine ISA — no objdump-style disassembler applies; LLVM SPIRV target is MCTargetDesc-only.)</p>
<ul>
<li><strong>LLVM disassembler:</strong> <a href='https://github.com/llvm/llvm-project/blob/8bd1f7f0e77138b8a5a310dd1d74e74510aa32a3/llvm/lib/Target/SPIRV/MCTargetDesc/SPIRVMCCodeEmitter.cpp'>llvm/lib/Target/SPIRV/MCTargetDesc/SPIRVMCCodeEmitter.cpp</a> — SPIR-V MC layer</li>
<li><strong>LLVM disassembler:</strong> <a href='https://github.com/llvm/llvm-project/blob/8bd1f7f0e77138b8a5a310dd1d74e74510aa32a3/llvm/lib/Target/SPIRV/MCTargetDesc/SPIRVInstPrinter.cpp'>llvm/lib/Target/SPIRV/MCTargetDesc/SPIRVInstPrinter.cpp</a> — SPIR-V instruction printer</li>
<li><strong>LLVM assembly emission / encodings:</strong> <a href='https://github.com/llvm/llvm-project/blob/8bd1f7f0e77138b8a5a310dd1d74e74510aa32a3/llvm/lib/Target/SPIRV/MCTargetDesc/SPIRVMCTargetDesc.cpp'>llvm/lib/Target/SPIRV/MCTargetDesc/SPIRVMCTargetDesc.cpp</a> — SPIR-V target desc</li>
</ul>
<p><strong>Gap:</strong> SPIR-V is a container IR, not a machine ISA — no objdump-style disassembler applies; LLVM SPIRV target is MCTargetDesc-only.</p>
<p><strong>GNU vs LLVM:</strong> N/A — container IR documented by Khronos registry (ch. 10).</p>

<h2>16.2 Gap ledger</h2>

<table>
<thead><tr><th>Family</th><th>GNU Binutils</th><th>LLVM</th><th>Closest open reference</th></tr></thead>
<tbody>
<tr><td>x86-64 (incl. AVX-512, AMX, APX)</td><td>yes</td><td>yes</td><td>QEMU target</td></tr>
<tr><td>AArch64 (incl. SVE/SVE2, SME/SME2)</td><td>yes</td><td>yes</td><td>QEMU target</td></tr>
<tr><td>RISC-V (base + V + matrix extensions)</td><td>yes</td><td>yes</td><td>QEMU target</td></tr>
<tr><td>POWER (POWER8-POWER12, PowerNV/pseries)</td><td>yes</td><td>yes</td><td>QEMU target</td></tr>
<tr><td>s390x (z/Architecture, incl. CPACF)</td><td>yes</td><td>yes</td><td>QEMU target</td></tr>
<tr><td>MIPS (incl. nanoMIPS, microMIPS)</td><td>yes</td><td>yes</td><td>QEMU target</td></tr>
<tr><td>LoongArch (LA32R/LA64R)</td><td>yes</td><td>yes</td><td>QEMU target</td></tr>
<tr><td>SPARC32 / SPARC64 (V9)</td><td>yes</td><td>yes</td><td>QEMU target</td></tr>
<tr><td>AVR (8-bit, ATmega/ATtiny — QEMU catalog)</td><td>yes</td><td>yes</td><td>QEMU target</td></tr>
<tr><td>m68k / ColdFire (QEMU catalog)</td><td>yes</td><td>yes</td><td>QEMU target</td></tr>
<tr><td>OpenRISC 1000 (QEMU catalog)</td><td>yes</td><td>**gap**</td><td>QEMU target</td></tr>
<tr><td>Renesas RX (QEMU catalog)</td><td>yes</td><td>**gap**</td><td>QEMU target</td></tr>
<tr><td>Xtensa (QEMU catalog; ESP32-class)</td><td>yes</td><td>yes</td><td>QEMU target</td></tr>
<tr><td>SuperH SH4 (QEMU catalog)</td><td>yes</td><td>**gap**</td><td>QEMU target</td></tr>
<tr><td>PA-RISC HPPA (QEMU catalog)</td><td>yes</td><td>**gap**</td><td>QEMU target</td></tr>
<tr><td>Alpha (QEMU catalog)</td><td>yes</td><td>**gap**</td><td>QEMU target</td></tr>
<tr><td>Xilinx/MicroBlaze (QEMU catalog)</td><td>yes</td><td>**gap**</td><td>QEMU target</td></tr>
<tr><td>Infineon TriCore (QEMU catalog)</td><td>**gap**</td><td>**gap**</td><td>QEMU target</td></tr>
<tr><td>NVIDIA (PTX + SASS)</td><td>**gap**</td><td>yes</td><td>vendor docs</td></tr>
<tr><td>AMD GPU (GCN / RDNA / CDNA)</td><td>**gap**</td><td>yes</td><td>—</td></tr>
<tr><td>Intel GPU (Xe / vISA / SPIR-V)</td><td>**gap**</td><td>yes</td><td>vendor docs</td></tr>
<tr><td>Apple GPU / Metal + Apple Neural Engine + Arm Mali/ETHOS</td><td>**gap**</td><td>**gap**</td><td>vendor docs</td></tr>
<tr><td>ASIC / NPU families (Hexagon, TPU, Neuron, Ascend, Gaudi, Tenstorrent, ANE, RKNPU, XDNA, Intel NPU)</td><td>**gap**</td><td>yes</td><td>QEMU target</td></tr>
<tr><td>SPIR-V (container IR)</td><td>**gap**</td><td>yes</td><td>vendor docs</td></tr>
</tbody>
</table>

<div class="takeaways"><strong>Takeaways — Disassembler &amp; assembly-generation sources</strong>
<ul>
<li>Every inventoried ISA family now has either verified objdump/gas + LLVM source links or an honest recorded gap — no family skipped silently.</li><li>Pinned refs: binutils-2_47 (<code>6ce87bbc521c</code>), llvmorg-23.1.8 (<code>8bd1f7f0e771</code>), QEMU master @ 2026-12-17; every cited file was probed present on 2026-12-17.</li><li>Encoding bitfields are documented per family in the injected `## Encoding & bitfields` sections of chapters 03-13; [not-checked] cells carry resolution paths.</li><li>Gaps are honest: NVIDIA SASS, Intel Xe/vISA, Apple Metal, most ASIC/NPU families have no open objdump/LLVM machine-code path; QEMU targets and vendor docs are the closest open references.</li></ul></div>
