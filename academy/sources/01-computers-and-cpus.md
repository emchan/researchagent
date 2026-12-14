# 1. Computers and CPUs: a recipe-following machine

## The one-sentence idea

A computer is a machine that reads a list of very simple instructions extremely fast, and
the **CPU** (central processing unit) is the tireless cook who follows the recipe step by
step: fetch an instruction, do the tiny thing it says, fetch the next one — billions of
times per second.

## Bits first: everything is numbers

Computers store information as **bits** — choices between 0 and 1. Eight bits make a
**byte**, enough for 256 values, which is why text characters, small numbers, and pixel
brightness all fit in bytes. A photograph, a song, and this paragraph are all, underneath,
long lists of bytes. When you hear "the file is 200 MB", picture 200 million of those
small switches, packed into storage.

## The CPU's loop: fetch, decode, execute

Inside the CPU, a small team of circuits repeats the same loop forever:

1. **Fetch** — grab the next instruction from memory (memory is the CPU's notebook).
2. **Decode** — work out what the instruction asks for: "add these two numbers",
   "copy this there", "jump to step 500 if that was zero".
3. **Execute** — actually do it, using fast scratch variables called **registers** and
   arithmetic units.
4. Go back to 1.

A program is just a recipe written in these tiny steps. Programs look impressive only
because there are so many steps: loading a web page might be billions of them, executed
in a blink because each step takes a fraction of a nanosecond-scale heartbeat (the
**clock**, measured in GHz).

Try it mentally with three instructions:

```python
# A tiny recipe: sum the numbers 1 + 2 + 3 + 4 + 5
total = 0
for n in [1, 2, 3, 4, 5]:
    total = total + n
print(total)   # 15
```

Every one of those lines becomes thousands of fetch-decode-execute cycles in machine
code, but the *idea* is exactly the loop above: small steps, repeated quickly.

## Memory: a hierarchy of sticky notes and warehouses

![CPU fetch-decode-execute loop and memory hierarchy](../assets/fig-cpu-memory.svg)

Fetching everything from main memory (RAM) every cycle would be too slow, so computers
keep a **memory hierarchy**, like an office:

- **Registers** — sticky notes in the cook's hand: fastest, tiniest.
- **Caches (L1/L2/L3)** — a desk drawer, then a nearby shelf: fast, small.
- **RAM** — a filing cabinet across the room: roomy, slower.
- **Storage (SSD/disk)** — the archive downstairs: huge, slowest, permanent.

Most of the art of fast programs is keeping the data you need *soon* as close to the CPU
as possible. Almost everything later in this Academy — GPUs, kernels, LLM inference — is
that same story told again at larger scale.

## Cores, threads, and why your laptop feels smarter than it is

A modern CPU has several **cores**: several cooks, each following its own recipe. The
operating system (Windows/macOS/Linux) is the maître d' who parcels out tasks (called
**processes** and **threads**) among the cooks and keeps them from fighting over the
notebook. Multitasking is an illusion of extremely fast turn-taking — the same trick as
a juggler keeping many balls in the air by touching each one in turn.

## Why CPUs are bad at some jobs (and that sets up GPUs)

A CPU spends much of its silicon being clever about *what to do next*: predicting branches,
juggling out-of-order instructions, handling one intricate task stream. That brilliance is
wasted when the real workload is "do the *same simple thing* to a billion items" — which
is exactly what graphics and AI mostly ask for. That mismatch is why Chapter 2 exists:
when the recipe is the same for everyone, hire a crowd instead of a genius.

**Check yourself**

1. In the loop above, why is fetching from RAM more expensive than using a register?
2. If a program is stuck in a loop doing nothing useful, which stage (fetch/decode/
   execute) is still burning cycles?
3. Why does adding a second core not double the speed of a program that is one single
   recipe with no parallel version? (Hint: one cook, one long recipe.)

**Go deeper in researchagent:** [`isa-sage`](../isa-sage/README.md) catalogues what CPU
instructions actually are; [`aihw`](../aihw/README.md) covers the memory hierarchy and
interconnects in hardware detail.
