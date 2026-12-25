# 11. gVisor vs User Mode Linux: two userspace kernels, two resource models

**Gist.** Both run a kernel in userspace, but with opposite emphases. gVisor (Sentry) intercepts
syscalls from the application and services them in a user-space kernel with its own network stack;
Gofer mediates file access; the resource model is per-container syscall interception — strong
isolation for untrusted code, cost per syscall boundary. UML runs a whole guest kernel as an ordinary
user process; the resource model is process scheduling — cheap to start, isolation bounded by the
host kernel's view of the guest.

**Rule of thumb.** Untrusted multi-tenant code → syscall-interception isolation (gVisor-class);
fast disposable build/test sandboxes → process-model isolation (UML-class). Neither changes what
benchmark scores measure: containment depth is orthogonal to agent capability (see `disruptive`
ch26).

**Where the detail lives.** Full mechanics, syscall-path costs and the isolation-vs-benchmark
cross-link: [appendix — gVisor vs UML](../appendix/index.html#11-gvisor-vs-user-mode-linux-two-userspace-kernels-two-resource-models).
Adjacent homes: `disruptive` ch26 (isolation substrate vs agent-security benchmarks), `hwaccel`
(runtime/driver paths).
