# 12. CPU features for better containers, and CPU features for Rust

## The one-sentence idea

Containers and Rust ask the CPU for opposite-but-complementary things: containers want hardware that
makes *many tenants* safe and efficient on one machine (isolation, QoS, encryption, virtualization —
the **tenant boundary**), while Rust wants hardware that enforces or backstops *one program's*
memory/control-flow safety (MMU, CFI, memory tagging, fast atomics — the **memory-safety boundary**);
both lean on the MMU for different reasons, and emerging hardware memory safety (MTE / PAC / CHERI)
is blurring the line between them.

## CPU features for better containers (the tenant boundary)

Containers are OS-level virtualization (namespaces, cgroups, seccomp, capabilities, overlayfs); the
CPU features that make them *better* are about isolation, quality-of-service, and confidentiality:

| Feature (vendor names) | What it buys containers |
| --- | --- |
| Virtualization + nested paging (Intel VT-x/EPT, AMD-Vi/NPT) | VM-based / sandboxed containers (Kata, gVisor KVM platform); EPT/NPT cut the memory-virtualization cost |
| RDT: CAT (L3 cache allocation), MBA (memory bandwidth), CMT/MBM (monitoring) | per-container cache + bandwidth QoS — the noisy-neighbor fix; container density without cache thrash |
| IOMMU / VT-d / AMD-Vi | DMA remapping + isolation for device passthrough (GPU, SR-IOV NIC) into a container; prerequisite for secure device assignment |
| Memory encryption (AMD SME/SEV/SEV-ES/SNP, Intel TME/MKTME + TDX, ARM CCA/RME Realm) | confidential containers — encrypt container memory from the host/hypervisor; hardware-enforced tenant isolation |
| Side-channel mitigations (L1D flush / core-clear on switch, cache partitioning, memory encryption) | reduce cross-container microarchitectural leakage (L1TF/MDS-class) |
| SMT control / core pinning; LSE atomics; more cores + NUMA | per-core isolation for latency-sensitive containers; faster lock-free runtime structures; density |

The unifying idea: containers need hardware that turns **one machine into many safe, metered
tenants** — the CPU features are isolation (virtualization, IOMMU, TEE), QoS (RDT/CAT/MBA), and
confidentiality (memory encryption). This is the hardware half of the container-isolation stack
(the software half — namespaces/cgroups/seccomp — is in the hwaccel container panels).

## CPU features for Rust (the memory-safety boundary)

Rust needs no special CPU feature to *run* — the borrow checker is compile-time. But several CPU
features matter for Rust's safety story and performance, and they sort into two fundamentally
different classes (a distinction the marketing names blur):

**Class A — control-flow integrity (CFI): makes corruption *unexploitable*, does not stop it.**
- **Intel CET** (Tiger Lake+): *shadow stack* (a hardware-protected second stack holding only return
  addresses; `call` pushes to both, `ret` compares and faults on mismatch) + *indirect branch tracking*
  (IBT — every indirect target begins with `endbr64`). Protects return addresses and function pointers.
- **Arm PAC** (pointer authentication — signs pointers/return addresses) + **BTI** (branch target
  identification — restricts indirect-branch landing pads).
- Caveat (measured): a heap overflow that overwrites a neighbour's length field is *still possible* on
  a CET-protected binary — CFI only helps if the next step is hijacking a return/indirect call. MSTest
  (TDSC 2025) found CET-SHSTK stronger against ROP than Arm PAC, and CET-IBT / Arm-BTI notably weaker.

**Class B — memory tagging / capability: catches or prevents the invalid access *itself*.**
- **Arm MTE** (Armv8.5-A): a 4-bit tag per 16-byte granule + a 4-bit tag in the pointer's top byte
  (built on TBI); every load/store compares pointer tag vs memory tag, so an overflow or use-after-free
  almost always faults. This is a *hardware spatial/temporal check* — closer to a runtime borrow checker
  for `unsafe` code than CFI is. (Overhead is high/variable — USENIX Sec 2026 — and it is not ideal for
  sandboxing, but an MTE-isolated shadow stack is compelling.)
- **CHERI** (Arm Morello, Microsoft CHERIoT): replaces pointers with 128-bit *capabilities* carrying
  address + bounds + permissions + a validity tag; every access is checked against the capability's
  bounds — **deterministic** spatial safety (vs MTE's probabilistic detection) and fine-grained
  compartmentalisation. Conceptually CHERI capabilities are the hardware analogue of Rust's bounded,
  linear pointers.

**The backstop and the performance features:**
- **MMU / paging / guard pages** (and the **MPU** on no-MMU embedded Cortex-M): turn an `unsafe`/FFI
  memory error into a fault — the hardware backstop under Rust's compile-time guarantee. (Embedded Rust
  uses MPU regions for isolation; SuM shows an MPU+FaultMask shadow stack at ~2.7% overhead.)
- **Atomics / concurrency:** Arm **LSE** (ARMv8.1+ large system extensions — atomic CAS/LDR/STR instead
  of load-linked/store-conditional, avoiding LL/SC livelock under contention) speeds Rust's lock-free
  code; the hardware memory model decides Rust's `Ordering` mapping (x86 TSO vs Arm weak + `dmb`).
- **SIMD:** AVX-512 (Intel/AMD), Arm SVE (scalable vector length), RISC-V V — exposed via `std::arch`;
  workload-dependent, same as any performance language. Large pages / TLB for throughput.

## The contrast — and where they meet

- **Containers** ask for hardware that protects the **tenant boundary** (isolation, QoS, encryption,
  virtualization, IOMMU): the machine as a multi-tenant resource. **Rust** asks for hardware that
  protects the **memory-safety boundary** (MMU backstop, CFI, MTE/CHERI, atomics): the program as the
  safety unit.
- The two classes map cleanly onto the two paradigms: **CFI protects control flow** (exploit
  mitigation — containers and Rust both want it at trust boundaries), while **memory tagging /
  capability protects data** (invalid-access prevention — this is what Rust's `unsafe` audit needs and
  what a container's intra-tenant compartmentalisation needs).
- **Shared substrate:** the MMU (containers: tenant isolation; Rust: backstopping `unsafe`), and both
  benefit from fast atomics and SIMD.
- **Convergence:** MTE-isolated shadow stacks; confidential containers (TDX/SEV-SNP/CCA-RME) hosting
  memory-safe languages; CHERI capabilities ≈ Rust's linear/bounded pointers in silicon; MTE as a
  hardware "borrow checker" for `unsafe` code. The boundaries blur: a confidential container is
  "container isolation at the hardware level," and CHERI/MTE are "Rust-like safety in hardware."
- **The insight:** the CPU features a paradigm needs reveal what it treats as the safety boundary. For
  containers it is the *tenant*; for Rust it is *memory safety*. Where the two meet — confidential
  computing running memory-safe code — is the emerging sweet spot.

<div class="takeaways"><strong>Takeaways — Ch 12</strong>
<ul>
<li>Containers want tenant-boundary hardware: RDT (CAT/MBA) for cache+bandwidth QoS, VT-x/EPT+NPT for sandboxed containers, IOMMU/VT-d for device passthrough, and memory encryption (SME/SEV, TME/TDX, ARM CCA/RME) for confidential containers.</li>
<li>Rust wants memory-safety-boundary hardware, in two classes: CFI (Intel CET shadow stack+IBT, Arm PAC/BTI) makes corruption unexploitable but does not stop it; memory tagging/capability (Arm MTE, CHERI) catches the invalid access itself.</li>
<li>The MMU is shared substrate — tenant isolation for containers, a backstop for unsafe/FFI code in Rust; the MPU serves no-MMU embedded Rust.</li>
<li>Arm LSE atomics speed Rust's lock-free code (avoiding LL/SC livelock); SIMD (AVX-512/SVE/RISC-V V) is workload-dependent for both paradigms.</li>
<li>CFI protects control flow, tagging/capability protects data — the distinction that maps onto exploit mitigation vs invalid-access prevention.</li>
<li>Convergence: MTE-isolated shadow stacks, confidential containers hosting memory-safe code, CHERI capabilities as hardware linear types — the tenant boundary and the memory-safety boundary meeting in confidential computing.</li>
</ul></div>

- **Sources (orientation):** Linux kernel docs (x86 CET shadow stack; ARM64 MTE); Arm MTE (Armv8.5-A,
  4-bit tags per 16-byte granule, TBI top-byte); Intel CET (shadow stack + IBT/endbr64, Tiger Lake+);
  Arm PAC/BTI; CHERI (Morello, CHERIoT — deterministic spatial safety); MSTest property-oriented memory
  safety test suite (TDSC 2025: CET-SHSTK vs Arm PAC, CHERI spatial safety); "ARM MTE Performance in
  Practice" (USENIX Security 2026: MTE overhead, MTE-isolated shadow stack); SuM shadow stack on
  Cortex-M (MPU+FaultMask, ~2.7%); Intel RDT (CAT/MBA/CMT/MBM); AMD SEV-SNP / Intel TDX / Arm CCA-RME
  (confidential computing); Arm LSE atomics (ARMv8.1+). Cross-links: academy ch19 (Rust vs C/C++ bug
  finding), ch13 (roles of the CPU), ch11 (gVisor vs UML); hwaccel docs container-agent-path,
  containerization-open-problems, dpu-ipu-nic-containers; disruptive source 19 (trusted foundry /
  packaging as the trust boundary).
> **See also:** the hardware-side treatment in [aihw](../aihw/index.html) (CPU roles taxonomy; ISA taxonomy).
