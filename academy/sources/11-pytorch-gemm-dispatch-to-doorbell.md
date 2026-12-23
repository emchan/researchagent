# 11. From `torch.mm()` to the doorbell: how a GEMM reaches the accelerator

## The one-sentence idea

One matrix-multiply call crosses eight worlds — Python dispatcher, math library, JIT
compiler, IR layers, command buffers, MMIO doorbell, device scheduler, interrupt — and
every world trades generality for speed; the end-to-end latency is the sum of their
fixed costs, not the FLOP time.

## Stage 1: the dispatcher decides *who* computes

`torch.mm(A, B)` enters the PyTorch C++ dispatcher, which picks a kernel from a
`DispatchKeySet` (here: AutogradCUDA + CUDA). For a plain GEMM the default backend is
ATen → **cuBLAS/cuBLASLt** on NVIDIA (a cached library handle per device); with
`torch.compile`, Inductor may instead emit a **Triton** template (chosen under
`max_autotune`) or keep the ATen call. The dispatcher is a runtime lookup, not a
compile: it chooses per op, per device, per autograd state.

| Layer | Decides | Cost per call |
| --- | --- | --- |
| Python → torch op | arg boxing, dispatch key | ~µs, amortized |
| Dispatcher (DispatchKeySet) | backend kernel choice | lookup, cached |
| Math library (cuBLAS/cuBLASLt) | tile shape, split-K, MMA family, epilogue | heuristic cache hit after first call |
| Triton JIT (if Inductor chose it) | tile/layout/pipeline decisions | first call compiles; cached on disk |

## Stage 2: the math library picks a kernel

cuBLASLt runs a heuristic (shape, layouts, precision, workspace) to select a kernel:
tile sizes, split-K factor, which MMA instruction family (`mma.sync` vs Hopper
`wgmma`), pipeline stages, and epilogue fusion (bias/GELU/ReLU fused in-library).
The choice is cached per problem signature; a new shape pays the heuristic once.
Fusion inside the library means the epilogue never round-trips to global memory.

## Stage 3: Triton JITs and fuses

`@triton.jit` compiles on first call with concrete argument shapes:

1. **Python AST → TTIR** (`tt` dialect, MLIR): hardware-independent tile ops
   (`tl.load`→`tt.load`, `tl.dot`→`tt.dot`); constant folding, CSE, DCE.
2. **TTIR → TTGIR** (`ttg`): the hard stage — **layout encodings** (`#blocked`,
   `#shared`, dot-operand/MMA layouts) decide thread↔data mapping; SMEM allocation
   for `tl.dot` operands via liveness; software pipelining (`num_stages`) overlaps
   load(N+1) with compute(N); coalescing; TMA/MMA lowering passes.
3. **TTGIR → LLVM IR**: `scf→cf`, `AllocateSharedMemory`, a Membar analysis that
   inserts `gpu.barrier`/`bar.sync` from shared-memory read/write intervals, then
   per-op patterns scalarize tile ops into per-thread registers/`shfl.sync`/SMEM and
   inline `mma.sync` asm fragments.
4. **LLVM IR → PTX** (NVPTX backend) → **ptxas → cubin** (real SASS with
   per-architecture register/SMEM allocation). The compiled kernel is cached on disk
   keyed by signature + constexprs; "fusion" is this stage: Inductor emits *one*
   Triton kernel whose TTGIR already contains load+compute+store, so the epilogue
   lives in the same SMEM/register budget as the GEMM.

## Stage 4: how IR layering becomes device assembly

MLIR's layering is the contract: each dialect is a typed layer (tt → ttg → llvm/nvvm →
llvm dialect → native LLVM IR → PTX virtual ISA → ptxas SASS). Layout encodings are
attributes, not comments: they say which thread holds which tile element, and the
conversion passes turn "thread t holds T[i,j]" into address arithmetic and instructions.
Register allocation and instruction scheduling happen in LLVM; the physical register
file and shared-memory carve-out per SM are decided by ptxas against the target's
occupancy limits — which is why the same source produces different SASS (and sometimes
different *numerics*, see the llm numerics note) per architecture.

## Stage 5: enqueue — command buffers, GPFIFO, doorbell

A launch does not hand work to the GPU and wait. The runtime/driver appends commands
into a **pushbuffer** (user-writable mapped memory — no syscall per enqueue), which a
**GPFIFO** ring indexes (driver advances GP_Put; GPU consumes GP_Get). Arguments are
packed into the command stream (parameter buffer in device memory or inline methods).
The driver then **rings the doorbell**: one MMIO write to a BAR0-mapped doorbell
register carrying the channel/context id. On PCIe this is a *posted* write — the CPU
continues immediately; reads (non-posted) cost a round trip and drivers avoid them.
Driver versions change the pattern: CUDA 11 alternated host↔GPU write domains per
command; CUDA 13 batches pushbuffer writes and notifies once (fewer PCIe transitions).

## Stage 6: the device receives and schedules

The GPU front-end (PBDMA / Host Interface) sees the doorbell write, fetches the new
GPFIFO entry, DMA-reads the pushbuffer span, parses methods, and hands compute work to
the work distributor. Channels are timesliced: the HW scheduler round-robins across TSGs
globally and cycles channels within the active TSG. Each kernel's launch descriptor
(grid, block, SMEM, registers — the QMD) constrains placement: a thread block lands on
an SM only if registers/SMEM/warp slots (and cluster shape) fit; blocks dispatch to any
SM satisfying the resource requirements. Per SM, warp schedulers issue ready warps;
occupancy is set by the register file and SMEM per block.

## Stage 7: async execution and the completion notification

The launch returns in microseconds while the kernel runs. Inside, `cp.async`/TMA
pipelines global→SMEM while tensor cores consume; `bar.sync` coordinates warps; the
last work item signals completion via a semaphore/fence write to mapped memory, and the
host learns of completion by one of: spinning on a mapped flag (low latency, burns a
core), `cudaEventSynchronize` blocking on an **MSI/MSI-X interrupt** (sleeps, wakes on
completion), or stream-ordering without host involvement. Event-driven designs (EDGE)
register kernels against doorbell registers so a launch is a single mapped write.
Completion detection mode changes *who pays*: polling costs CPU, interrupts cost wake
latency (~µs), and neither is on the critical path if the stream stays full.

## Stage 8: the latency budget — what CPU and PCIe determine

| Component | Typical magnitude | What determines it |
| --- | --- | --- |
| First launch (context init) | 10–15 ms | driver/context setup, once per process |
| Launch API call (CPU) | ~2–2.6 µs stable | runtime+driver path, no syscall (mapped pushbuffer) |
| Doorbell + fetch + dispatch | ~0.7–1 µs PCIe RT class | posted write vs non-posted read; BAR mapping (WC vs UC) |
| HW scheduler queue | ~µs; jumps to ~8 µs/launch at >16k blocks | block count, channel/TSG contention |
| PCIe small transfer (1 KB H2D/D2H) | ~10–11 µs fixed | driver submit path + link round trip; then line rate |
| Pure PCIe link round trip | ~621 ns (nvbandwidth) | link gen/width, flow control, payload |
| Completion notify | sub-µs (poll) to ~µs (interrupt) | spin vs MSI-X, interrupt coalescing |
| Dependency/ordering | variable | stream/graph ordering, device availability |

Four materially different causes hide behind one "launch latency" number: host
readiness (thread descheduled), runtime/command-buffer cost, dependency ordering, and
device availability — profiler traces collapse them. Fixes differ: CUDA graphs remove
per-launch CPU cost; batching removes PCIe round trips; affinity fixes NUMA doorbell
crossings; stream depth hides completion notify. `temperature=0` does not fix numerics:
reduction order varies with batch/TP/SM count independently of any of this (llm
numerics note).

<div class="takeaways"><strong>Takeaways — Ch 11</strong>
<ul>
<li>The dispatcher chooses the backend per op; the math library or the Triton JIT chooses the kernel; both cache per signature.</li>
<li>Triton's TTGIR layout encodings are the contract between tile-level IR and per-thread instructions; fusion happens there, in one SMEM/register budget.</li>
<li>MLIR layering (tt → ttg → llvm → PTX → SASS) is how tile ops become registers and barriers; ptxas fixes physical occupancy.</li>
<li>Enqueue is a mapped-memory write plus one posted MMIO doorbell; no syscall, no wait.</li>
<li>The device front-end DMA-fetches pushbuffers and the HW scheduler places blocks under register/SMEM limits.</li>
<li>Completion is a semaphore write plus spin-or-interrupt; the mode decides who pays, not whether.</li>
<li>End-to-end latency is a sum of fixed costs (context init, API, doorbell, scheduler, PCIe RT, notify), not FLOP time; CUDA graphs and batching remove the recurring ones.</li>
</ul></div>

- **Sources (orientation):** PyTorch blog "Triton kernel compilation stages"; Triton
  docs/dialects and compiler pipeline write-ups (AST→TTIR→TTGIR→LLVM→PTX→ptxas);
  ICPP'26 driver command-stream study (GPFIFO GP_Put/GP_Get, BAR0 doorbell, PBDMA,
  CUDA 11 vs 13 write patterns); UNC RTAS'24 (streams→pushbuffers, channels→runlists,
  HW scheduler/TSG round-robin); CUDA Programming Guide (block dispatch resource
  constraints); EDGE PACT'19 (doorbell-registered event kernels, 300-cycle dispatch,
  700 ns PCIe RT); NVIDIA Nsight blog (launch latency definitions, ~20 µs including
  API); launch-latency benchmarks (RTX 5090/A100 ~2.3–2.6 µs stable; >16k blocks
  ~8.2 µs; PCIe 1 KB H2D ~10–11 µs; nvbandwidth 621 ns RT); eunomia.dev (four causes
  of launch latency). Cross-links: [aihw PCIe](../aihw/index.html),
  [hwaccel collectives](../hwaccel/docs/collectives.html), llm numerics note
  (rounding/reduction order), hwaccel hw-dependent-bugs note (timing races).
