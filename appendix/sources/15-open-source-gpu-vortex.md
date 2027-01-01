# 6. A textbook open-source GPU: Vortex

> **Why this chapter exists.** Chapters 2 and 5 described GPUs as black boxes you call
> through CUDA. **Vortex** is a *full-stack, open-source* GPU you can read end to end:
> the ISA, the RTL, the simulator, and the compiler are all in one Apache-2.0 repository
> ([github.com/vortexgpgpu/vortex](https://github.com/vortexgpgpu/vortex)). It is the
> closest thing computing has to a "textbook GPU you can hold" — every layer that NVIDIA,
> AMD, Intel, Qualcomm and Apple hide behind a driver is here, in the open, built on
> RISC-V. If you want to *understand* a GPU rather than just use one, this is the chapter.

![Vortex system stack](../assets/fig-vortex-system.svg)

## 6.1 What Vortex is

- **A full-stack open RISC-V GPU.** Each "GPU core" is a **5-stage in-order RISC-V CPU**
  (RV32IMAFC / RV64IMAFDC) plus a block of **SIMT hardware** that turns ordinary RISC-V
  cores into a throughput processor. Developed at **Georgia Tech** (Hyesoon Kim's group;
  lead developer Blaise Tine, now an assistant professor at UCLA).
- **Open license.** Apache-2.0: use, modify, and ship it commercially. Unlike a gated
  vendor NDA, the RTL and toolchain are public.
- **It runs on things you can buy.** The same source targets a **C++ cycle simulator
  (`simx`)**, an **RTL simulator**, and **physical FPGAs** — Intel/Altera Arria 10 and
  Stratix 10, and Xilinx/AMD Alveo U200/U250/U280/U50, Versal V80, VCK5000 boards.
- **Scales by configuration.** Core count, wavefront size, threads per core, and ALU count
  are build-time parameters; a single FPGA has hosted **32–64 cores (≈1024 hardware
  threads) at ~200–250 MHz** in published work.
- **No compiler surgery.** Vortex extends RISC-V with only **six new instructions**, so
  stock RISC-V toolchains (GCC/LLVM) work with minimal changes — the same "small ISA
  extension" trick Chapter 14 described for RISC-V itself.

## 6.2 The six instructions that make it a GPU

Everything Vortex adds to RISC-V is these six instructions. Learn them and you have read
the "GPU ISA":

| Instruction | What it does | GPU analogue |
|---|---|---|
| **`wspawn`** | activate a number of wavefronts at a given PC | launch a thread block / grid |
| **`tmc`** | set the **thread mask** (which lanes of a wavefront are active) | warp/vote masks, `__ballot` |
| **`split`** | push divergence state (mask + path) onto the **IPDOM stack** | warp divergence handling |
| **`join`** | pop the IPDOM stack and **reconverge** the wavefront | `__syncthreads`-style reconvergence |
| **`bar`** | wavefront barrier (local or global scope) | `__syncthreads()`, grid barrier |
| **`tex`** | texture sample/filter for the graphics pipeline | texture unit, `tex()` |

![Vortex SIMT execution and divergence](../assets/fig-vortex-simt.svg)

The diagram above is the heart of the GPU. A **wavefront** (Vortex's word; NVIDIA says
"warp", AMD says "wavefront") is a group of threads that execute *one* instruction on
*many* lanes at once. When the code branches, the hardware uses `split`/`join` and the
**IPDOM stack** to run each path in turn — the same "divergent branches serialize" rule
from Chapter 2, now visible as six instructions instead of a vendor mystery.

## 6.3 The execution model, side by side

Vortex proves the SIMT model is *architecture*, not a vendor secret. The mapping below is
the single most useful table in this chapter:

![GPU terminology across vendors](../assets/fig-gpu-terminology.svg)

| Concept | Vortex (RISC-V) | NVIDIA | AMD | Intel |
|---|---|---|---|---|
| Group of locked-step threads | **wavefront** | warp (32 lanes) | wavefront (64 lanes) | SIMD-8 / XVE group |
| Per-group program counter + mask | wavefront scheduler + IPDOM stack | warp scheduler + reconvergence | wavefront front-end | EU scheduler |
| On-chip scratchpad | shared memory / scratchpad | shared memory (per SM) | LDS (per CU) | SLM (per Xe core) |
| Compute block | GPU core (RISC-V + SIMT) | SM (Streaming Multiprocessor) | CU (Compute Unit) | Xe core |
| Wide math units | RISC-V **V** vector extension | Tensor Cores | Matrix Cores (CDNA) | XMX (Xe-Core) |
| Global memory | DDR / HBM | GDDR / HBM | GDDR / HBM | GDDR / HBM |
| Programming API | OpenCL 1.2 / Vulkan / HIP | CUDA | ROCm / HIP | oneAPI / SYCL |

Read that table once and every GPU marketing deck stops being exotic: **the structure is
the same; only the names change.** Vortex's names lean academic/RISC-V ("wavefront",
"thread mask", "IPDOM"); the vendors ship identical structure under proprietary labels.

## 6.4 Memory hierarchy

![Vortex vs commercial GPU memory hierarchy](../assets/fig-vortex-memory.svg)

Vortex reproduces the hierarchy from Chapter 2 level for level: **registers** (per
thread, ~0 cycles) → **L1 caches + an optional shared-memory/scratchpad** (per core/block)
→ **L2/L3** (cluster-shared) → **global memory** (DDR or HBM, off-chip). The differences
are emphasis, not shape:

- Vortex exposes **per-core L1 I-cache and D-cache** and an optional **scratchpad/shared
  memory** the way an NVIDIA SM exposes shared memory — you manage it for coalescing.
- A **multi-bank, non-blocking high-bandwidth cache** feeds the cores, the same idea as a
  commercial GPU's memory subsystem: wide, fast, and only useful if your access pattern is
  coalesced.
- Because it is open, you can *change* any level — add a scratchpad, resize the L2, swap
  the interconnect — and measure the effect. No vendor NDA required.

## 6.5 The system stack, end to end

The system diagram in §6.1 is a real data path:

1. **Host CPU** launches kernels through **OpenCL 1.2** (via POCL), **Vulkan**, or **HIP**.
2. Commands cross **PCIe** to the **command processor (AFU)** on the FPGA, which dispatches
   work to the core clusters.
3. Each **core cluster** holds N RISC-V GPU cores with private L1 + optional shared memory,
   backed by cluster-shared **L2/L3** and **global memory** (DDR/HBM).
4. The **simx simulator** runs the exact same bitstream model on a workstation before you
   ever touch hardware — the "textbook" part: you can single-step a wavefront.

Newer Vortex releases also add a **graphics fixed-function pipeline** (rasteriser, texture
units, output merger), **hardware ray-triangle/BVH traversal**, and **tensor-core-style
matrix units with WGMMA and 2:4 structured sparsity** — i.e., Vortex has grown from a
GPGPU into a full graphics + AI GPU, in the open.

## 6.6 A kernel, and the same kernel in CUDA

Vortex's OpenCL path means the kernel below is portable; the CUDA column is the NVIDIA
spelling of the identical idea:

```c
// ---- Vortex (OpenCL 1.2) : vector add, one work-item per element ----
__kernel void vadd(__global const float *a,
                   __global const float *b,
                   __global float *c, const int n) {
    int i = get_global_id(0);          // which lane/among the wavefront
    if (i < n) c[i] = a[i] + b[i];    // one FMA per thread; coalesced
}
// host: clEnqueueNDRangeKernel(..., global_work_size = {n}, ...)

// ---- NVIDIA CUDA : the same kernel --------------------------------
__global__ void vadd(const float *a, const float *b, float *c, int n) {
    int i = blockIdx.x * blockDim.x + threadIdx.x;   // same idea, vendor names
    if (i < n) c[i] = a[i] + b[i];
}
// host: vadd<<<(n+255)/256, 256>>>(a, b, c, n);
```

The structure is identical: a grid of threads, each computing one element, coalesced
global loads/stores. Vortex just calls the group a **wavefront** and lets you inspect the
thread mask with `tmc`; CUDA calls it a **warp** and hides the mask. That is the whole
difference between "using a GPU" and "owning one."

## 6.7 Why a "textbook GPU" matters

- **Education.** You can teach GPU architecture from source instead of slides: the ISA is
  six instructions, the pipeline is the five stages from Chapter 14, the memory hierarchy
  is Chapter 2. Every abstraction a student needs is inspectable.
- **Research baseline.** Architects use Vortex/simx to test new ideas (coherence,
  consistency, scheduling, vector extensions) without vendor hardware.
- **A credibility check on the vendors.** When you can build the same structure in the
  open and hit a fraction of the performance, you learn exactly what the proprietary
  optimizations (tensor cores, async copy, distributed shared memory) are actually buying.
- **RISC-V convergence.** Vortex is why "RISC-V GPU" stopped being a joke: the same open
  ISA that gives you a clean CPU (Chapter 14) gives you a clean GPU, and the two share a
  toolchain and a mental model.

## 6.8 Check yourself

1. Name the six Vortex ISA extensions and the GPU concept each one replaces.
2. A wavefront hits an `if/else`. Walk through `split`, the IPDOM stack, and `join` to
   explain how the lanes reconverge — and why divergent branches cost throughput.
3. Map "wavefront → warp → wavefront(AMD) → SIMD-8(Intel)" and "shared memory → LDS →
   SLM" using the terminology table. What does *not* change across vendors?
4. Vortex runs on simx, RTL simulators, and FPGAs from the same source. Why is that
   property valuable for teaching and research that vendor GPUs do not offer?
5. Chapter 14 said RISC-V stays small by adding only a few instructions. Chapter 15 shows
   the same discipline for a GPU. What is the shared design principle?

## 6.9 Inside a Vortex core: functional units and the pipeline

Each Vortex "GPU core" is the Chapter 14 five-stage RISC-V pipeline (IF/ID/EX/MEM/WB) plus a
SIMT block that turns it into a throughput processor. The functional-unit inventory, with the
vendor analogue for each:

| Unit | What it does | Vendor analogue |
|---|---|---|
| 5-stage in-order RISC-V pipeline | scalar control path: fetch/decode/execute/memory/writeback per wavefront | the CPU core pipeline of Ch 14; SM/CU scalar front-end |
| Wavefront scheduler + IPDOM stack | per-wavefront PC and active mask; pushes/pops divergence paths on `split`/`join` | warp scheduler + reconvergence stack |
| `tmc` thread-mask register | selects which lanes of a wavefront are active per instruction | vote/ballot masks, `__ballot` |
| `bar` barrier unit | local or global wavefront barrier | `__syncthreads()`, grid barrier |
| `tex` unit | texture sample/filter | texture unit, `tex()` |
| RV F/D FPU + V vector unit | float math and wide SIMT math; newer releases add tensor-style matrix units (WGMMA, 2:4 sparsity) | CUDA cores / Tensor Cores / Matrix Cores / XMX |
| LSU + coalescer | merges lane addresses into memory transactions; load/store queues | memory coalescer, LD/ST units |
| Per-core L1 I/D + optional scratchpad | private cache and managed shared memory | per-SM L1 + shared memory / LDS / SLM |
| Cluster L2/L3 + global DDR/HBM | shared hierarchy to off-chip memory | cluster-shared L2 + GDDR/HBM |

Execution model: a **wavefront** is a group of threads in locked step; the core issues one
instruction per cycle per wavefront (in-order within a wavefront), and hides latency by
interleaving *multiple resident wavefronts* — the same thread-level parallelism trick every
vendor GPU uses, now visible as six instructions instead of a vendor mystery.

## 6.10 Dispatch and scheduling

1. **Host enqueue** — the runtime (OpenCL 1.2 via POCL, Vulkan, or HIP) writes commands into a
   device command ring; on FPGA/PCIe platforms a doorbell MMIO write rings the command processor
   (AFU) on the device (§6.5).
2. **Workgroup scheduler** — maps workgroups / compute units onto core clusters and cores
   (static round-robin or dynamic, build-time configurable); a `bar` with local scope syncs
   inside one core, global scope syncs across cores through the coherent fabric.
3. **Per-core wavefront scheduler** — each cycle picks among resident wavefronts using
   ready/valid interlocks: operand-ready scoreboard checks, `bar` wait states, and IPDOM stack
   state. In-order per wavefront, interleaved across wavefronts — throughput-optimized, not
   latency-optimized, exactly like a vendor warp scheduler.
4. **Divergence** — `split` pushes the divergent path (mask + PC) onto the IPDOM stack, `join`
   pops it; masked-off lanes (`tmc`) idle but do not stall the wavefront, they simply are not
   executing. Divergent branches serialize the paths — the same rule as §6.2.

The mapping to vendor schedulers is one line: Vortex wavefront scheduler ≈ NVIDIA warp
scheduler ≈ AMD wavefront front-end ≈ Intel EU scheduler (see the terminology table, §6.3).

## 6.11 Memory access and host interaction

- **Coalescing** — the LSU coalescer merges lane addresses into as few memory transactions as
  the pattern allows: contiguous lane addresses collapse to one transaction; strided or
  random patterns cost more transactions per wavefront. This is the single biggest software-
  controlled cost in the hierarchy (§6.4).
- **Hierarchy** — registers (per thread) → per-core L1 I/D + optional scratchpad → cluster
  L2/L3 → global DDR/HBM. Atomics (RV A extension) provide global-scope synchronization;
  `bar` provides local scope.
- **Host path** — commands cross PCIe as MMIO writes to a command ring (doorbell); bulk data
  moves by DMA; completion returns as an interrupt/queue event; on coherent platforms host
  pointers are usable by the device (unified addressing). The simx simulator and RTL sim run
  the identical bitstream model, so the memory path you study in simulation is the path on the
  Alveo board.
- **Path table** — doorbell MMIO ≈ `cuLaunchKernel` enqueue; command ring ≈ BAR0 queue;
  DMA ≈ `cudaMemcpy`; interrupt ≈ completion event; coherent mapping ≈ unified virtual memory.

## 6.12 Dual- and multi-sourcing

- **GPU stack multi-sourcing** — CUDA is single-source by design; ROCm/HIP and oneAPI/SYCL are
  portable layers over it; Vortex is Apache-2.0 open RTL + toolchain, the only fully
  multi-sourceable option in the table (§6.3). HIP doubles as a translation layer: the MOAT
  agent-ported CUDA→HIP example (agentic-ecosystem, hwaccel "MOAT") is multi-sourcing in
  practice — an agent does the porting, the vendor layer does the rest.
- **FPGA → ASIC** — Vortex's one-source-many-targets property (simx, RTL sim, Arria 10 /
  Stratix 10 / Alveo) is a design-space multi-sourcing lever: prototype and teach on FPGA,
  tape out the same RTL to TSMC/Samsung/Intel/GF when the design settles. Open RTL is what
  makes foundry multi-sourcing realistic (textbook-CPUs chapter §5.11).
- **Build-time configuration** — core count, wavefront size, threads per core and ALU count are
  build parameters: the same source multi-sources across performance points, which vendor
  SKUs fix in silicon.
- **Risk framing** — vendor lock-in (price, EOL, export control) versus open-RTL multi-source
  cost (verification burden, ecosystem fragmentation). The CPU-side trade is the textbook-CPUs chapter §5.11.

## Takeaways — Ch 15

- Vortex is a **full-stack open RISC-V GPU** (Apache-2.0, Georgia Tech): RISC-V cores +
  SIMT hardware, extensible by exactly **six instructions** (`wspawn`, `tmc`, `split`,
  `join`, `bar`, `tex`).
- The SIMT model is the same as every vendor's: a **wavefront/warp** of locked-step
  threads, hardware divergence via an IPDOM stack, coalesced global memory, a shared-memory
  scratchpad, and a register→L1→L2/L3→global hierarchy.
- It runs on a **cycle simulator, RTL sim, and real FPGAs** (Arria 10/Stratix 10, Alveo)
  from one source, scaling to 32–64 cores (~1024 threads) per device — a GPU you can read,
  change, and teach from.
- The vendor table (wavefront/warp, shared memory/LDS/SLM, SM/CU/Xe-core) is the proof
  that GPU architecture is a *pattern*, not a proprietary secret.
