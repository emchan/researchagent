# 8. Hardware memory tagging: locks and keys for memory safety

**Gist.** Memory-safety bugs (buffer overflows, use-after-free) keep dominating real-world
vulnerability reports, and pure-software detectors are too slow for production. The hardware
answer is *memory tagging*: give each granule of memory a small "lock" tag, put the matching
"key" tag in the pointer, and let the CPU check key-vs-lock on access. Arm has shipped this
since Armv8.5-A as **MTE**; on x86 the answer arrived as **ChkTag**, jointly announced by
Intel and AMD in October 2025 through the x86 Ecosystem Advisory Group and renamed
**Memory Tagging Technology (MTT)** when the *Converged Baseline Architecture Specification,
Revision 1.0* was published on **December 15, 2026**. MTT is still a specification: no
shipping silicon has been announced, and the AMD processor supplement and LLVM compiler
patches are listed as "coming soon".

## Why hardware is being asked to help

- **Sanitizers are debuggers, not deployables.** ASan/MSan-class tools trade large
  slowdowns and memory overhead for detection, which confines them to CI and
  pre-production. Production fleets need detection that costs single-digit percentages at
  worst, ideally only where software asks for it.
- **Memory-safe languages don't cover everything.** Rust and friends migrate new code
  slowly; decades of C/C++ (kernels, drivers, databases, browsers) stay. Tagging lets the
  *allocator* protect heap objects even when parts of the call chain are uninstrumented —
  uninstrumented code simply runs unchecked, which is a deliberate compatibility trade.
- **Tags catch the bug at its origin.** A mismatch fires before the corrupted pointer is
  used for control flow — the class of bug memory-safety reports keep attributing to
  use-after-free and overflow chains.

## The lock-and-key model

All shipping designs share one shape:

1. Split memory into granules (Arm: 16 bytes; MTT: 16 or 64 bytes).
2. Store a small **allocation tag** per granule in metadata the CPU reads on access.
3. Store a matching **pointer tag** in unused bits of the linear address.
4. On a tagged access, compare pointer tag vs allocation tag; mismatch → fault.

Because a tag is only 4 bits, detection is *probabilistic*: a stray access has a 1/16
chance of colliding with a plausible tag. That is accepted — the goal is cheap, always-on
bug *finding* in the field, not a hard security boundary. MTT's own goals document says it
explicitly: it does not protect a victim from malicious software running in the same
security domain.

## Arm MTE: what already ships

Arm MTE (Armv8.5-A, widely deployed in Android flagships since 2023) puts the 4-bit
pointer tag in the top byte of the address under Top-Byte-Ignore, and keeps granule tags
in a hidden physical tag region. Checking is on for tagged mappings and off elsewhere, and
Android exposes it through `malloc` wrappers and hardware-tagged memory modes. It is the
practical reference point every new design gets compared against. Its **x86 equivalent** is
[MTT](#from-lam-to-chktag-to-mtt) — the same lock-and-key model, taken up in
the next section.

## From LAM to ChkTag to MTT

x86 got there in steps:

- **LAM (Linear Address Masking)** made unused linear-address bits ignored by the
  hardware, so software could stash metadata in pointers — a mechanism, not a safety
  policy.
- **ChkTag** (October 2025) was Intel+AMD's proposal to build a real checking model on
  that substrate, unified across both vendors through the x86 Ecosystem Advisory Group.
- **MTT v1.0** (December 15, 2026) is the converged baseline: a single 70-page spec that
  both companies' supplements extend. The same publication batch allocated **BMI3**
  (CPUID.7.1:ECX[13]) alongside MTT (CPUID.7.1:ECX[6]).
- Linux is converging **LAM's tag width to 4 bits** to match MTT and MTE (lkml
  discussion, February 2026), so the ecosystem is standardizing on one tag width.

## How MTT works (spec mechanics)

- **Pointer format:** the 4-bit tag lives in linear-address bits **60:57**; when MTT is
  active for an address, canonicality checks skip exactly those bits (everything else
  stays canonical). Bit **63** selects the address-space half, and the effective table tag
  is computed by XORing the stored tag with bit 63 — which lets a mapped zero page stand
  in for "untagged" in both halves.
- **Granules and tables:** tags cover 16-byte or 64-byte granules, configured
  independently for the low and high halves of the address space. Tags sit in a flat
  **tag table in ordinary virtual memory** (one byte packs two 4-bit tags), with base
  addresses in two new MSRs — **MTT_LO (6E8h)** (may be context-switched) and **MTT_HI
  (6E9h)** (supervisor, fixed across processes) — and a global enable **CR4.MTT (bit
  33)**. Tag-table pages can be committed on demand, so physical memory is only spent
  where tags are actually initialized.
- **Pay-as-you-go checking:** a single-byte **`{ct}` prefix** can turn nearly any memory
  instruction into a checked one (including masked-vector, gather/scatter, and REP
  MOVSB/STOSB forms), and standalone instructions do explicit checks: **`CHKLDTAG`**
  (loads, static sizes 1–64 bytes), **`CHKSTTAG`** (stores), **`CHKLDTAGR` /
  `CHKSTTAGR`** (dynamic address ranges), plus **`INVTAG`** (invalidate tag-cache
  entries after software writes a tag table) and **`LODTAGINS`**. A mismatch raises the
  new **#TV (tagging-violation) exception**.
- **Four modes per half:** off, unchecked (address masking only), store-only checking,
  or load-and-store checking — so a deployment can start with writes-only coverage.
- **Single-binary story:** on legacy processors without MTT the new instructions execute
  as NOPs, and compilers may elide checks for accesses proven safe (memory-safe
  languages, static analysis) — the "instrument only what matters" model.

## MTE and MTT side by side

| Dimension | Arm MTE | x86 MTT |
|---|---|---|
| Tag width | 4 bits | 4 bits |
| Granularity | 16 bytes | 16 or 64 bytes, per address-space half |
| Pointer tag location | top byte (Top-Byte-Ignore) | bits 60:57, bit 63 selects half |
| Tag storage | hidden physical tag region | flat tag table in virtual memory |
| Check trigger | every tagged access when enabled | opt-in: `{ct}` prefix or `CHK*` instructions |
| Modes | tagged/untagged mappings | off / mask-only / store-only / load+store, per half |
| Status (2026-12) | shipping (Armv8.5-A, Android) | spec v1.0 published; no silicon announced |

## Status, gaps, and what is honestly unknown

- **No silicon yet.** The spec's own notice says the products are in the design phase;
  both the AMD supplement and the LLVM patches are marked "coming soon" in the
  x86ag/mtt repository. Expect the first real overhead numbers only when silicon and
  compilers land.
- **Overhead is [not-checked].** No independent benchmarks exist for MTT; the honest
  expectation is "small when checks are elided, proportional to checked accesses
  otherwise", but that is reasoning from the design, not measurement.
- **Probabilistic by construction.** 4-bit tags mean missed detections are expected at
  scale; MTT is a field debugger for memory-safety bugs, not an exploit barrier — the
  spec says as much.
- **Heap first.** The baseline targets the most vulnerable memory (the heap); protecting
  stacks or globals is possible but needs more software cooperation.

**Cross-links:** the deployment stakes are in the
[security backporting matrix](../applications/index.html#security-backporting-matrix);
the Arm-side architecture context is in the [ISAgent aarch64
chapter](../isagent/index.html#ch04); tagging sits alongside the isolation mechanisms in
the [gVisor vs User Mode Linux chapter](#4-gvisor-vs-user-mode-linux-two-userspace-kernels-two-resource-models).

## Sources

- [Memory Tagging Technology (MTT) Converged Baseline Architecture Specification,
  Revision 1.0](https://x86ecosystem.org/wp-content/uploads/2026/12/x86-mtt-arch-spec-v1.0-2.pdf)
  — x86 Ecosystem Advisory Group, December 15, 2026 (primary source for all spec
  mechanics above).
- [x86ag/mtt repository](https://github.com/x86ag/mtt) — baseline spec, Intel supplement
  link, "coming soon" status for the AMD supplement and LLVM patches (accessed
  2026-12-31).
- [ChkTag: x86 Memory Safety](https://www.intel.com/content/www/us/en/newsroom/news/client-computing/chktag-x86-memory-safety.html)
  — Intel newsroom, October 2025 (original announcement as ChkTag).
- [AMD and Intel celebrate first anniversary of the x86 Ecosystem Advisory
  Group](https://amd.com/en/blogs/2025/amd-and-intel-celebrate-first-anniversary-of-x86-ecosystem-advisory-group-driving-the-future-of-x86-computing)
  — AMD, October 2025 (ChkTag milestone framing).
- [Software Robustness When AI Finds the Bugs](https://www.intel.com/content/www/us/en/security/security-practices/blogs/software-robustness-when-ai-finds-the-bugs.html)
  — Intel security blog (MTT goals and heap focus).
- [Shorten the default LAM tag width](https://lkml.iu.edu/2602.3/00865.html) — Linux
  kernel list, February 2026 (convergence on 4-bit tags).
- [Arm MTE learning path](https://learn.arm.com/learning-paths/mobile-graphics-and-gaming/mte_on_pixel8/how-to-2/) —
  Arm, for the MTE reference behaviour.

<div class="takeaways"><strong>Takeaways — Ch 8</strong>
<ul>
<li>Memory tagging pairs a small lock tag per memory granule with the same key tag in the pointer; the hardware faults on mismatch, catching overflow and use-after-free bugs where they happen.</li>
<li>Arm MTE made 4-bit, 16-byte-granule tagging a shipping reality; x86 answered with ChkTag (October 2025), converged as the MTT v1.0 specification on December 15, 2026.</li>
<li>MTT's distinguishing choices: tags in pointer bits 60:57, the tag table in ordinary virtual memory, checking opted into per instruction, and four modes per address-space half — a pay-as-you-go design meant for deployed binaries.</li>
<li>MTT runs as NOPs on legacy CPUs and compilers may elide proven-safe checks, so one binary spans old and new hardware.</li>
<li>As of December 2026 it is specification only: no silicon, no measured overheads, and by design a probabilistic field debugger rather than an exploit barrier.</li>
</ul></div>
