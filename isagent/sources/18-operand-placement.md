# Operand placement: register count vs register-memory operands

This chapter answers D9 (register count vs register-memory operands): how the three operand
placement classes differ, what each costs when absent, and what a compiler can and cannot
compensate for. The classification axis is the same one the ISA atlas uses elsewhere: how many
memory operands an ALU operation may take.

## 18.1 The three placement classes

| Class | Memory operands per ALU op | Examples (year, GPR count) | Instruction count | Memory-bandwidth demand |
|---|---|---|---|---|
| Register-register (load/store) | 0 | CDC 6600 (1963, 8); ARM (1985, 16); MIPS (1985, 32); SPARC (1987, 32); PowerPC (1992, 32); Alpha (1992, 32); RISC-V; AArch64; POWER | highest (load+store pairs) | lowest (operands stay in the register file) |
| Register-memory | ≤1 | IBM 360/370 (1964, 18); PDP-11 (1970, 8); 68000 (1980, 16); Intel 80386/x86-64 (1985/2003, 8/16 GPR) | intermediate | intermediate |
| Memory-memory | all | VAX (1977, 16); stack machines | lowest (per op) | highest (every op touches memory) |

Source of the class history: the Cornell CS 3410 table and the Elsevier historical-perspectives
figure reproduce the same machine-by-machine sequence (accumulator → register-memory →
memory-memory → load/store), which is the standard taxonomy (0/1/all memory operands per op).

## 18.2 What each class costs, and who pays

**Memory-memory minimizes instruction count but maximizes bandwidth demand.** The VAX evidence
(UIowa lecture 36): memory-to-memory instructions reduce machine-code instruction count, but
*minimum run-time is achieved by using as many register-to-register instructions as possible*,
because memory-to-memory forms maximize CPU-to-memory bandwidth demand and memory-access
conflicts. Patterson's 1985 study makes the same point from the other side: by an instruction-count
metric memory-to-memory looks "best" and register-to-register "worst" — which is exactly why the
metric misleads once memory is the bottleneck.

**Register-memory saves density but destroys operands.** The IBM 801/System-370 history (IBM
RC25146) shows the cost: most 801 operations replaced one operand with the result
(operand destruction), making operand reuse costly; when System/370 arrived, compilers kept the
801 code-generation patterns and simply left the RX add-from-memory-to-register forms *unused*,
replacing them with load + register-register sequences. Density won on paper; the datapath lost in
practice for reused operands.

**Load/store buys decode simplicity and operand symmetry.** Register-to-register ops with only
load/store touching memory give fixed-length or narrowly-varied encodings, fast decode (helping
pipelining and superscalar issue), and operands that survive until explicitly overwritten — the
property compilers exploit for reuse (Ars Technica's RISC-vs-CISC history; Duke lecture notes).
The cost is instruction count and code density: an operation with two memory operands becomes
load+load+op+store.

**Register count is the third dial.** 16 GPRs (x86-64) vs 32 (RISC-V/ARM/POWER/AArch64) vs 128
(IA-64, with rotation). More registers = fewer spills but more index bits per instruction and a
larger register file (port count grows with read ports); fewer registers = denser encodings but
spill traffic to memory. POWER's history (32 GPR + 32 FP, vector set grown 32→64 in ISA 2.06)
shows the vector set growing independently of the GPR count: the placement question is per register
*file*, not per machine.

## 18.3 Can compilers compensate?

Partially, and in a fixed order:

- **Code density / instruction count:** yes, mostly — scheduling, rematerialization and loop
  transformation recover much of the load/store tax; this is the compensation that makes a
  load/store ISA competitive on bandwidth-bound code.
- **Operand destruction:** no — a destroyed operand is a destroyed operand; the compiler can
  reorder or copy, but every fix spends an instruction or a register (the 801/S370 story is the
  worked example: compilers simply abandoned the memory-operand forms).
- **Memory-bandwidth demand:** no — bandwidth contention is a hardware property; adding register
  operands to a memory-memory ISA moves the demand, it does not remove it.
- **Register count:** no — spill behavior follows the architecture; a compiler can only allocate
  better within the fixed file.

Net: operand placement is a *guarantee-class* property in the ch17 sense — the compiler converts
the missing feature into a cost (instructions, energy, bandwidth headroom) but cannot erase it.
This is why the placement classes survived side by side (x86 register-memory vs RISC load/store)
instead of one winning: each class's cost lands on a different resource (density vs bandwidth vs
decode), and workloads pick the class whose scarce resource they have least of.

## 18.4 Cross-links

- ch17 (feature gaps & compiler compensation): the same layered compensation answer, applied to
  feature classes rather than operand placement.
- ch03/04/05 (x86-64, AArch64, RISC-V): per-family operand forms and encoding widths.
- `evolution` stack-insight diagram: register file size as a compute-layer constraint.

## References

| # | Reference | Type | What it supports |
|---|---|---|---|
| 1 | Cornell CS 3410 lecture: RISC, CISC, and ISA variations — https://www.cs.cornell.edu/courses/cs3410/2025sp/lectures/14-isa.pdf | course | class taxonomy; machine/year/GPR table |
| 2 | Elsevier historical perspectives fig 2.21 — https://booksite.elsevier.com/9780124077263/downloads/historial%20perspectives/section_2.21.pdf | book | GPR count over time; VAX hybrid note |
| 3 | Ars Technica: RISC vs CISC (1999) — https://arsenica.com/features/1999/10/rvc | article | load/store innovation: addressing modes + register count |
| 4 | Duke ECE252 lecture notes: instruction sets — https://courses.cs.duke.edu/fall06/cps220/lectures/2-isa.pdf | course | register-register storage model; RISC machine list |
| 5 | Patterson, Reduced Instruction Set Computers (1985) — https://www.cs.ucf.edu/courses/cda5106/summer02/papers/risc-patterson.pdf | paper | memory-to-memory "best" by instruction count; operand destruction |
| 6 | IBM RC25146: Power ISA report excerpt — https://dominoweb.draco.res.ibm.com/reports/rc25146.pdf | vendor | 801 operand destruction; S370 RX forms unused |
| 7 | UIowa 22C lecture 36 (VAX memory operands) — http://homepage.divms.uiowa.edu/~jones/arch/notes/36cache.html | course | VAX min run-time via register-to-register; bandwidth conflicts |
| 8 | CERN: brief history of computer architecture evolution (1996) — https://cds.cern.ch/record/399391/files/p147.pdf?version=1 | paper | load/store restriction; single-cycle optimization |
| 9 | IBM J. R&D 34(1): 801 register allocation history — https://bitsavers.informatik.uni-stuttgart.de/pdf/ibm/IBM_Journal_of_Research_and_Development/341/ibmrd3401C.pdf | journal | result-replaces-operand formats; allocation cost |
