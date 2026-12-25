# 11. gVisor vs User Mode Linux: two userspace kernels, two resource models

## The one-sentence idea

Both gVisor and UML replace the host kernel's syscall interface with a userspace kernel
for the workload; the difference is *how the guest kernel sees resources*: UML virtualizes
hardware internally (fixed guest footprint, like a VM), gVisor treats resources as
threads and memory mappings (process-like footprint, no virtualized hardware translation).

## What UML does

User Mode Linux runs a Linux kernel as a userspace process on a host kernel. The guest
kernel gets virtualized hardware (its own "machine": virtual disks, NICs, memory layout),
so from inside, a UML guest looks like a small VM: fixed guest physical resources, a real
guest kernel image, real guest boot. Isolation is as strong as the host kernel's protection
of the UML process; compatibility is high (it *is* Linux); footprint is VM-shaped (fixed
guest memory, guest kernel image).

## What gVisor does

gVisor's Sentry *is* the kernel for the sandbox: it intercepts application syscalls and
implements a Linux-like interface in Go, in userspace, **without virtualized hardware
translation**. Resources are threads and memory mappings — a process-like model — so there
is no fixed guest physical footprint, no guest kernel image to boot, and startup is
container-fast. Per the gVisor docs, this is "similar to UML, although UML virtualizes
hardware internally and thus provides a fixed resource footprint": gVisor keeps the
process model's flexibility and low fixed cost, paying (a) reduced application
compatibility — it implements a subset of syscalls/proc/sys files — and (b) higher
per-syscall overhead (every syscall crosses into the Sentry and back out as a *filtered,
Sentry-chosen* host syscall).

## Where the boundaries sit

- **gVisor**: application → Sentry (Go userspace kernel) → host kernel (Sentry chooses and
  restricts the host syscalls it makes); a Gofer process mediates filesystem access via 9P;
  seccomp/LSM layers add defense-in-depth; `runsc` plugs the whole thing into Docker/K8s as
  an OCI runtime. Memory safety of the kernel itself comes from Go (bounds checks, no
  use-after-free) — a kernel written in a language that cannot C-space-overflow.
- **UML**: application → guest Linux kernel (a real, C kernel image) → host kernel. The
  guest kernel is as trustworthy as the host's process isolation of the UML process;
  compatibility is near-native because it *is* Linux; footprint and boot cost are VM-shaped.
- **Neither is a syscall filter** (seccomp/AppArmor restrict; they re-implement) and
  **neither is machine-level virtualization** (KVM/Xen expose virtual hardware to a guest
  kernel). Kata/Firecracker sit in the VM camp; gVisor and UML sit in the userspace-kernel
  camp, differing in resource model.

## Which to pick

- High-density untrusted code, fast cold start, process-like scaling → gVisor (no fixed guest
  footprint; sub-second starts; Go memory safety).
- Full syscall ABI, real Linux guests, nested virtualization, kernel-module-like needs →
  UML or a microVM (Kata/Firecracker), accepting fixed guest footprint and boot cost.
- Accelerators: gVisor's GPU/TPU/RDMA support is platform-specific and narrower than
  passthrough/virtualization paths; UML adds another translation layer for device I/O.

## Sources

- gVisor docs ("What is gVisor?", architecture guide, platforms/compatibility pages);
  gVisor.dev "How is this different?" (not a syscall filter, not a VM; UML comparison).
- User Mode Linux documentation/kernel docs; Kata/Firecracker docs for the VM-camp contrast.
- Cross-links: hwaccel docs container-agent-path (sandbox substrates), containerization-open-problems
  (syscall-subset gaps), dpu-ipu-nic-containers (enforcement placement).
