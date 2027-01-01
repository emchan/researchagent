# 5. Textbook CPUs: MIPS and RISC-V

> **Why this chapter exists.** Every other chapter talks about CPUs the way a driver
> talks about a car. This one opens the hood and names the parts. **MIPS** and
> **RISC-V** are the two architectures most textbooks use to teach real CPU design,
> because both are clean, small, and honest: MIPS because it *invented* the teaching
> style in the 1980s, RISC-V because it is the open standard a generation of students
> can actually download, simulate, and extend. Learn one and you can read the other,
> and most of "how a CPU works" stops being magic.

![Five-stage pipeline timing chart](../assets/fig-mips-riscv-pipeline.svg)

## 5.1 The RISC idea, in one paragraph

In 1985 John Hennessy's group at Stanford and, separately, David Patterson's group at
Berkeley noticed the same thing: the complex instructions of the era (CISC — x86, VAX)
were slowing CPUs down, and a small set of *simple, fixed-length, regularly-encoded*
instructions executed faster when pipelined. That idea is **RISC** (Reduced Instruction
Set Computer). Its rules, which both MIPS and RISC-V follow, are:

1. **Simple instructions, one "job" each.** Add, load, store, branch. Complex work is
   a *sequence* of simple steps, not one mega-instruction.
2. **Large register file.** ~32 general-purpose registers so operands live on-chip, not
   in memory.
3. **Load/store architecture.** Only `load`/`store` touch memory; every arithmetic
   instruction works register-to-register.
4. **Fixed-length encoding.** Every instruction is the same size (32 bits, or 16 with
   the compressed extension), so fetch and decode are trivial.
5. **Pipelining.** Overlap many instructions so one finishes per cycle.

Patterson and Hennessy shared the **2017 ACM Turing Award** for exactly this. MIPS is the
architecture that proved the idea commercially; RISC-V is the open standard that let
everyone build on it.

## 5.2 The five-stage pipeline

A textbook CPU is described as five stages. Every RISC pipeline you will ever read is a
variation on this:

| Stage | Does | Typical work |
|---|---|---|
| **IF** — Instruction Fetch | read the instruction at the PC | I-cache access, `PC + 4` |
| **ID** — Instruction Decode / Register read | decode the opcode, read two source registers | register file read, immediate sign-extend |
| **EX** — Execute | ALU operation, address calculation, or branch resolution | ALU, `rs1 + imm`, compare |
| **MEM** — Memory access | load/store data memory | D-cache access |
| **WB** — Write Back | write the result into the register file | register file write |

![CPU datapath with forwarding](../assets/fig-cpu-datapath.svg)

The timing chart above is the whole trick: with five stages and enough instructions in
flight, a *new* instruction completes every cycle even though any single instruction
takes five. The hard parts are the **hazards** that stop this:

- **Data hazard** — an instruction needs a value an earlier one has not produced yet.
  Fixed by **forwarding** (bypass the ALU result straight back) or by a **stall**
  (a pipeline bubble).
- **Control hazard** — a branch changes the PC, but the next instructions were already
  fetched. Fixed by **branch prediction**, or (in MIPS) by the **branch delay slot**.

## 5.3 Instruction encoding: MIPS vs RISC-V

Both use 32-bit words, but they slice the bits differently. RISC-V deliberately uses
**six** formats (R, I, S, B, U, J) and scatters immediates so that the register fields
stay in the *same bit positions* across formats — which is why a RISC-V decoder can read
`rs1`/`rs2`/`rd` without first decoding the format.

![Instruction encoding bit fields](../assets/fig-mips-riscv-formats.svg)

Reading the diagram:

- **MIPS R-type**: `opcode(6) | rs(5) | rt(5) | rd(5) | shamt(5) | funct(6)`. The
  `funct` field picks the exact operation when `opcode` is the special `0` (REGIMM).
- **MIPS I-type**: `opcode(6) | rs(5) | rt(5) | immediate(16)` — used for `addi`,
  `lw`, `sw`, `beq`.
- **MIPS J-type**: `opcode(6) | target(26)` — `j`, `jal`.
- **RISC-V**: the same 32-bit word, but split into `opcode(7) | rd(5) | funct3(3) |
  rs1(5) | rs2(5) | funct7(7)` for R-type, and the S/B/U/J variants move the immediate
  around so the *source register fields never move*.

A concrete comparison — the same operation, `x = y + z`, in both assembly languages:

```asm
# MIPS: add two registers into a third
    add  $t0, $t1, $t2      # $t0 = $t1 + $t2   (R-type: rd, rs, rt)
    addi $t0, $t0, 1         # $t0 = $t0 + 1     (I-type: rt, rs, imm)
    lw   $t3, 0($t0)         # load word; address = base($t0) + 0
    sw   $t3, 4($t0)         # store word

# RISC-V: the same thing, note the operand order and x-registers
    add  x5, x6, x7          # x5 = x6 + x7   (rd, rs1, rs2)
    addi x5, x5, 1
    lw   x28, 0(x5)          # load; ABI name sp = x2
    sw   x28, 4(x5)
```

Notice the RISC-V `add rd, rs1, rs2` order (`destination first`) versus MIPS
`add rd, rs, rt`. That single convention difference trips up every port.

## 5.4 Registers and calling conventions

Both architectures give you 32 general-purpose registers, and both **hardwire register 0
to zero** — writing to it is discarded, reading it yields 0. That "free" zero is used
constantly (`add rd, rs, zero` is a move; `beq rs, zero, target` is "if rs == 0 branch").

| Role | MIPS name | RISC-V ABI name | RISC-V number |
|---|---|---|---|
| hardwired zero | `$zero` / `$0` | `zero` | x0 |
| return address | `$ra` / `$31` | `ra` | x1 |
| stack pointer | `$sp` / `$29` | `sp` | x2 |
| global pointer | `$gp` / `$28` | `gp` | x3 |
| thread pointer | — | `tp` | x4 |
| arguments | `$a0`–`$a3` | `a0`–`a7` | x10–x17 |
| return value | `$v0`–`$v1` | `a0`–`a1` (by convention) | x10–x11 |
| temporaries | `$t0`–`$t9` | `t0`–`t6` | x5–x7, x28–x31 |
| saved / callee | `$s0`–`$s7` | `s1`–`s11` | x8–x9, x18–x27 |

The RISC-V **ABI** (application binary interface) gives the physical x-regs friendly
names (`ra`, `sp`, `a0`, …) the way MIPS gave `$`-names. The calling conventions match
too: arguments in `a0`–`a7`, return in `a0`/`a1`, caller-saved `t*` vs callee-saved
`s*` — the same discipline as MIPS and, later, the same as RISC-V's own psABI.

## 5.5 MIPS: the architecture that taught a generation

![MIPS vs RISC-V](../assets/fig-mips-vs-riscv.svg)

- **Origin.** Stanford MIPS project (Hennessy), commercialised by MIPS Computer Systems
  (1985); the ISA was later owned by MIPS Technologies and the company absorbed by SGI
  (1992). Variants: MIPS-I → MIPS-III (64-bit) → MIPS32/MIPS64 → **microMIPS**
  (16-bit compressed, for embedded).
- **Signature quirk: the branch delay slot.** After a branch, the *next* instruction
  always executes, branch taken or not. Compilers fill it with useful work (or a `nop`).
  RISC-V dropped this; its branches are PC-relative with no delay slot.
- **Bi-endian.** MIPS CPUs could be configured big- or little-endian at the hardware
  level — a flexibility RISC-V does not offer by default.
- **Where it actually ran.** SGI IRIX workstations, the **Nintendo 64** (NEC VR4300,
  ~93 MHz), the **Sony PlayStation 1** (MIPS R3000A, ~33 MHz) and **PlayStation 2**
  (Emotion Engine R5900, ~294 MHz), and a long tail of Broadcom set-top/router SoCs.
- **Why it lost.** MIPS licensed its ISA (royalties, fragmentation) and missed the mobile
  wave that ARM (also RISC, but freely licensable and later open-ish via the ARMv8/v9
  ecosystem) rode. The lesson is in the comparison table: an *open, royalty-free* standard
  beats a *licensed* one at the same technical level.

## 5.6 RISC-V: the open standard

![RISC-V modular ISA](../assets/fig-riscv-modular.svg)

RISC-V began at **UC Berkeley in 2010** (Krste Asanović's group; David Patterson as
advisor). The "V" is the fifth in the Berkeley RISC sequence (RISC-I … RISC-V). Its
defining property is **modularity**: a tiny *base* integer ISA plus optional extensions,
each with a single letter.

| Extension | Meaning | Notes |
|---|---|---|
| **I** | Base integer ISA (RV32I / RV64I / RV128I) | ~40 instructions; the foundation |
| **E** | Embedded (16 registers instead of 32) | MCU-class |
| **M** | Integer multiply/divide | `mul`, `div`, `rem` |
| **A** | Atomic instructions | `lr.w`/`sc.w`, AMOs — for locks/semaphores |
| **F** | Single-precision float (32-bit) | `f` registers, `flw`/`fsw` |
| **D** | Double-precision float (64-bit) | adds `f64` |
| **C** | Compressed (16-bit encodings) | like ARM Thumb; cuts code size ~25–30% |
| **V** | Vector extension | scalable-vector (RVV) for AI/HPC |
| **B** | Bit manipulation | `zbb` etc. |
| **H** | Hypervisor | virtualisation |

The naming is mechanical: **RV64GC** = RV64 base + **G** (the general subset
I-M-A-F-D) + **C** (compressed). **RV32IMC** is the classic microcontroller core.
**RV64GCV** adds vectors — the configuration showing up in RISC-V AI accelerators.

Two more RISC-V specifics worth memorising:

- **No condition codes.** Unlike x86/ARM (which set flags), RISC-V comparisons *write a
  register*: `slt`/`sltu` (set-on-less-than) produce 0/1, and branches test that register.
  This keeps the datapath uniform and the ISA small.
- **Privileged modes + paging.** The **M**achine, **S**upervisor, and **U**ser modes
  (plus the **H**ypervisor extension) define privilege; **Sv32/Sv39/Sv48** define
  page-based virtual memory. An OS runs in S-mode, applications in U-mode, and the
  machine-mode firmware (like OpenSBI on an embedded board) sits underneath.

![CPU fetch-decode-execute loop and memory hierarchy](../assets/fig-cpu-memory.svg)

## 5.7 What a real RISC-V program looks like

The same "sum an array" kernel in both assembly languages, to make the correspondence
concrete:

```asm
# ---- MIPS: sum int array a[0..n) into v0 -------------------------
#   $a0 = base, $a1 = n, $v0 = sum
        addi  $v0, $zero, 0        # sum = 0
        addi  $t0, $zero, 0        # i = 0
loop:
        beq   $t0, $a1, end        # if i == n, done (delay slot next)
        sll   $t1, $t0, 2          # t1 = i*4 (word offset)
        add   $t2, $a0, $t1        # t2 = &a[i]
        lw    $t3, 0($t2)          # load a[i]
        add   $v0, $v0, $t3        # sum += a[i]
        addi  $t0, $t0, 1          # i++
        j     loop
end:
        # $v0 holds the sum; jr $ra to return

# ---- RISC-V: identical logic, cleaner ------------------------------
#   a0 = base, a1 = n, a0 = sum on return
        li    t0, 0                # sum = 0   (pseudo: addi x0)
        li    t1, 0                # i = 0
loop:
        beq   t1, a1, end          # no delay slot — branch is exact
        slli  t2, t1, 2            # t2 = i*4
        add   t3, a0, t2
        lw    t4, 0(t3)
        add   t0, t0, t4
        addi  t1, t1, 1
        j     loop
end:
        mv    a0, t0               # return sum in a0
        ret                        # pseudo: jalr x0, 0(ra)
```

The RISC-V version is a line shorter per loop because there is no delay slot to fill and
the pseudo-instructions (`li`, `mv`, `ret`) hide the awkward encodings. That is the
practical payoff of the design choices in §5.3 and §5.6.

## 5.8 Check yourself

1. Why does RISC-V keep `rs1`/`rs2`/`rd` in the *same bit positions* across all six
   formats, and what does that save the decoder?
2. MIPS has branch delay slots; RISC-V does not. What does the compiler do with the slot
   in MIPS, and what does RISC-V do instead to keep the pipeline full?
3. Both architectures hardwire register 0 to zero. Give two uses of a "free zero."
4. Why is "no condition codes" (RISC-V) a simplification compared with x86/ARM flags?
5. Name the RISC-V extension letters for multiply, atomics, single/double float, and
   compression, and decode **RV64GC**.

## 5.9 The five stages, one at a time

Every five-stage CPU in this chapter — MIPS or RISC-V — moves the same five objects through
the same five pipeline registers. Per stage: what enters, what leaves, what can stall it, and
the circuits that implement it.

| Stage | What happens | Key control signals | Hazard it owns | Characteristic circuits |
|---|---|---|---|---|
| **IF** | Take PC, fetch instruction, compute PC+4; branch-target adder resolves taken branches | `pc_en`, `fetch_stall`, `branch_flush` | taken-branch flush (bubble in IF/ID) | PC register bank, PC+4 adder, I-cache SRAM, instruction-align mux |
| **ID** | Read two source registers; decode opcode→control; compare rs1/rs2/rd against in-flight loads | `reg_read_en`, `id_stall`, `flush` | load-use stall; same-cycle write vs read | multi-ported register file, decode PLA/ROM, comparator bank |
| **EX** | ALU op, immediate generation, branch compare + target, forwarding mux picks operand sources | `alu_op`, `fwd_sel_a/b`, `branch_taken` | data hazards (forwarding network) | ALU slice (carry-lookahead / carry-select), barrel shifter, forwarding mux |
| **MEM** | Data-cache address = base+offset; load/store; miss buffer; write-back | `mem_read/write`, `miss_pending`, `stall` | cache-miss stall; store→load ordering | D-cache SRAM, tag comparators, store buffer, miss queue |
| **WB** | Mux selects write source (ALU, memory, PC+4, immediate); clocked write to register file | `wb_sel`, `reg_write_en` | write vs read same cycle (write-first forwarding) | 3:1 write mux, clocked register write port |

Stage-by-stage, the contracts are: **IF** promises ID an instruction every cycle unless a
taken branch or fetch stall inserts a bubble; **ID** promises EX two operands or a stall, and
owns the only stall forwarding cannot remove (load-use: the load's data does not exist until
MEM); **EX** promises MEM a result or a branch decision; **MEM** promises WB data or a miss
stall; **WB** promises the register file a written value or a no-op. The pipeline registers
between stages (`IF/ID`, `ID/EX`, `EX/MEM`, `MEM/WB`) are just banks of edge-triggered
flip-flops (or latches in two-phase designs) that make those promises contractual.

## 5.10 The circuits under the stages

- **6T SRAM cell** — two cross-coupled inverters plus two access transistors on word/bit
  lines. Why SRAM (not 1T1C DRAM) for register files and caches: no refresh, same-process as
  logic, random access; the 6T cell is the area unit every cache and register file is budgeted
  against.
- **Register file** — read-port count dominates area (two reads + one write per cycle per
  stage); this is why `x0`/`$zero` is free (the write port is ignored) and why write-first
  vs read-first forwarding changes when a same-cycle write is visible to a read.
- **Adders** — ripple-carry (cheap, carry chain delay grows linearly), carry-lookahead
  (generate/propagate tree, logarithmic depth), carry-select (duplicate ripple banks + mux).
  A one-cycle ALU add needs CLA or carry-select (or a Manchester-chain carry) at any sane clock.
- **ALU slice** — the one-bit slice (sum, carry-out, overflow, zero) rippled into an N-bit ALU;
  the barrel shifter is log2(N) stages of muxes, which is why shifts are as cheap as adds.
- **Muxes and pass transistors** — transmission gate vs bare pass transistor: the transmission
  gate restores full swing (no threshold drop), which is why pipeline registers and clock
  gating use them.
- **Clocking** — single-phase edge-triggered vs two-phase latch designs; clock gating for
  power; the clock tree is the reason in-order pipelines still need careful physical design.
- **Hazard hardware** — an interlock FSM (stall/flush signals) or a scoreboard; the forwarding
  mux network compares EX/MEM and MEM/WB destination tags against ID/EX source tags and selects
  bypass paths. Forwarding removes most data hazards but never the load-use one.
- **Branch prediction** — a branch history table + branch target buffer replace the compiler-
  filled MIPS delay slot; this is why RISC-V could drop delay slots and MIPS could not.
- **Caches** — tag SRAM plus comparators; write-through vs write-back; store buffer and load
  queue keep store→load ordering; coherence across cores is previewed here and paid for in
  Chapter 15.

## 5.11 Dual- and multi-sourcing

- **ISA licensing** — MIPS Technologies sold per-core licenses with royalties (a single-source
  commercial model); RISC-V is an open specification with no license fee, which is exactly what
  makes the ISA multi-sourceable: SiFive, Andes, BOOM, XiangShan and Ibex cores all implement the
  same RV64GC baseline. The MIPS→ARM→RISC-V migration is the worked example of an ISA
  multi-sourcing event.
- **Core IP multi-sourcing** — with an open ISA, a buyer can dual-source a core from two vendors;
  the risk moves from "can we get a license" to integration verification and toolchain divergence.
- **Foundry multi-sourcing** — the same RTL can target TSMC, Samsung, Intel Foundry or Global-
  Foundries; open RTL (Chapter 15's Vortex is the proof) makes foundry multi-sourcing realistic,
  proprietary RTL rarely does.
- **Toolchain multi-sourcing** — GCC and LLVM both target RISC-V; the RV64GC baseline keeps
  binaries portable across vendors.
- **Risk framing** — single-source lock-in (price, EOL, export control) versus multi-source cost
  (verification burden, divergence, support). The GPU side of the same trade is covered in the
[Vortex chapter](#6-a-textbook-open-source-gpu-vortex).

## Takeaways — Ch 14

- RISC = simple fixed-length instructions, ~32 registers, load/store, pipelining; Hennessy
  and Patterson won the 2017 Turing Award for it.
- The five stages are IF/ID/EX/MEM/WB; the hard parts are data and control hazards, fixed
  by forwarding/stalls and branch prediction (or MIPS delay slots).
- MIPS (1985, licensed, delay slots, bi-endian) taught the style and ran the N64/PS1/PS2;
  RISC-V (2010, open, modular M/A/F/D/C/V, x0=zero, no delay slots) is the open standard.
- Same operations, different operand order (`add rd,rs,rt` vs `add rd,rs1,rs2`) and
  encoding — learn one, read the other.
