# 2. Parallelism and GPUs: hire a crowd, not a genius

## The one-sentence idea

A **GPU** (graphics processing unit) bets the opposite way from a CPU: instead of a few
very clever workers, it fields an enormous crowd of simple workers that all do the *same*
instruction at the *same* time on *different* pieces of data.

> **Simple animation:** [Tensor parallelism — a simple animation](tensor-parallel-animation.html) —
> step through how one matrix multiply is split across N GPUs (column-parallel cut → local GEMM →
> row-parallel cut → all-reduce), and how that compares with pipeline / data / expert parallelism.

## Why graphics forced this design

Drawing a modern scene means computing the color of millions of pixels, and every pixel
undergoes nearly the same shading recipe. In the 1990s–2000s, graphics hardware grew into
a machine for repeating one recipe over a huge grid of data. When researchers realized
that training neural networks is mostly the *same* kind of work — huge grids of identical
arithmetic — GPUs became AI machines almost overnight.

## Threads, warps, and the crowd's discipline

On a GPU you write a program as if for one worker, called a **thread**, but the hardware
executes threads in groups:

- A **warp** (NVIDIA) or **wavefront** (AMD) is a group of 32 (or 64) threads that execute
  the same instruction in lockstep, each on its own data. Think of a dance troupe: one
  choreography, many dancers.
- Threads are organized into **blocks** (workgroups on AMD) that cooperate on a tile of
  work and can share a small fast scratchpad memory.
- Blocks are distributed across many **SMs/CUs** (streaming multiprocessors / compute
  units), each SM running several warps whose instructions interleave while others wait
  on memory.

Because the whole warp follows one instruction stream, the GPU doesn't waste silicon on
per-thread cleverness; it spends it on arithmetic units. The catch: if threads in a warp
want to do *different* things (an `if` that splits them), the warp must serialize the
branches — the crowd can only follow one choreography at a time (this is called
**divergence**, and later chapters will keep meeting it).

## A supermarket analogy for CPU vs GPU

![CPU vs GPU: few powerful cores versus many SIMT lanes](../assets/fig-cpu-vs-gpu.svg)

Summing a receipt is a CPU job: sequential, branchy, dependent on the previous step.
Scanning ten thousand receipts to total every item is a GPU job: the same addition,
repeated independently ten thousand times. Rule of thumb: *independent repetitions* →
GPU; *long chains of dependent decisions* → CPU. GPUs still rely on CPUs to launch work,
feed data, and handle everything irregular.

## Memory, again — but with a firehose

GPUs stream enormous amounts of data: a model or image may not fit in the fast on-chip
memories at all. Three ideas carry most of the practicality:

- **Coalescing:** when the 32 threads of a warp touch 32 neighboring addresses, the memory
  system serves them in one efficient trip; scattered addresses cost up to 32 trips.
  Layout your data so neighbors stay neighbors.
- **Occupancy:** having more warps resident per SM than you strictly need hides memory
  latency — while one warp waits for data, another computes. More dancers on stage cover
  the pauses.
- **Bandwidth:** GPUs pair with very wide, fast memory ([HBM](../aihw/index.html)) precisely because the crowd
  eats data at a ferocious rate; Chapter 6 turns this into the "memory-bound vs
  compute-bound" distinction. That HBM bandwidth is not free: stacked DRAM costs roughly
  three times the wafer area per bit of ordinary DDR5 — the reasons (TSVs, bank/interface
  parallelism, base logic die, stacked-die yield) are itemized in the
  [aihw report](../aihw/index.html#hbm-wafer-tax).

## A different rendering bet: tile-based GPUs

Mobile/Apple-style GPUs use **tile-based deferred rendering**: geometry is sorted into
screen tiles first, then each tile is shaded entirely on-chip before moving on, saving
memory traffic. Desktop/PC GPUs traditionally shade in immediate mode across the whole
frame. Same crowd, different traffic plan.

**Check yourself**

1. A warp's threads take different branches. What does the hardware do, and why is it slow?
2. Your data array is ordered so thread *i* reads element *i* — good or bad for
   coalescing? What if thread *i* reads element `i * 1000`?
3. Give one task that is a perfect GPU fit and one that is a terrible fit, and say why in
   terms of independence.

**Go deeper in researchagent:** the Kernel Academy track in this subproject walks 24
real kernel families; [`hwaccel`](../hwaccel/index.html) catalogues how real libraries
exploit GPUs across vendors; [`isagent`](../isagent/index.html) Ch. 7–8 details NVIDIA
PTX/SASS and AMD GPU execution models.

<div class="takeaways"><strong>Takeaways — Ch 2</strong>
<ul>
<li>A GPU runs many simple threads in lockstep warps, applying the same instruction to different data.</li>
<li>When threads in a warp diverge into different branches, execution must serialize, reducing efficiency.</li>
<li>Coalesced memory access, occupancy, and wide memory bandwidth are central to practical GPU performance.</li>
<li>Independent repetitions suit GPUs; long dependent, branchy chains suit CPUs, which still launch and feed GPU work.</li>
<li>Mobile tile-based rendering shades whole screen tiles on-chip to save traffic, unlike traditional immediate-mode desktop rendering.</li>
</ul></div>
