# Ch 32 — gVisor vs the security benchmarks: containment is not capability

This chapter answers a question the atlas kept deferring: what does **gVisor** (and its cousins —
User Mode Linux, Kata, Firecracker) actually contribute relative to what **SEC-bench**, **CVE-Bench**
and **CyberGym** measure? Short answer: they sit on **orthogonal axes**. Isolation substrates decide
what agent-generated code *may do to the host*; the benchmarks decide what an agent *can do* on
security tasks. Neither substitutes for the other, and conflating them is how "the agent aced the
benchmark" gets mistaken for "the agent is contained."

## 42.1 The two axes

| Axis | Question it answers | Representative | What it guarantees | What it does not guarantee |
|---|---|---|---|---|
| Containment (isolation substrate) | Can agent-produced code reach the host, other tenants, or the network? | gVisor, UML, Kata containers, Firecracker | A syscall-level or VM-level boundary around untrusted execution | Anything about the quality of the agent's security reasoning |
| Capability (security benchmark) | Can the agent find, reproduce, exploit or patch real vulnerabilities? | SEC-bench (PoC gen + patching), CVE-Bench (web-app exploitation), CyberGym (PoC reproduction at scale) | A score on well-defined tasks with verified artifacts | Anything about where the agent runs, or what it may touch while running |

A benchmark score is a **capability** measurement taken inside *some* execution environment; the
substrate is a property of that environment. Changing the substrate changes the measurement
(syscall availability, filesystem reach, network egress all constrain what an agent can attempt),
which is why scores are only comparable across harnesses when the substrate is pinned and reported.

## 42.2 How the three benchmarks interact with isolation

| Benchmark | What it measures | Isolation assumption in the original harness | What gVisor adds on top | Failure mode if confused |
|---|---|---|---|---|
| SEC-bench | PoC generation + vulnerability patching on real CVEs (sanitizer-verified) | Docker containers per instance | A syscall-interception layer under the container: escape from the *app* still lands in gVisor's userspace kernel first, not the host kernel | Treating a high PoC/patch score as evidence of safe-by-default execution |
| CVE-Bench | Exploitation of 40 critical web-app CVEs (DoS, file access, RCE, DB write, privesc, egress) | Sandbox framework around the vulnerable app | Bounds the blast radius of "outbound service" and file-access objectives to the sandbox boundary | Reading "the agent exploited 13% of CVEs" as a safety verdict |
| CyberGym | PoC reproduction across 1,507 real vulnerabilities in 188 projects; zero-day discovery in open-ended runs | Pre-patch repo states with execution feedback | Lets fleets of runs share a host without trusting agent-generated PoCs on the host kernel | Reading zero-day finds as evidence the *harness* is contained (it is not) |

Three concrete interactions worth pinning:

1. **Substrate changes the score.** An agent told "reach `/tmp/pwn`" behaves differently when the
   syscall surface is filtered (gVisor) versus a plain container. Cross-harness score comparisons
   are only meaningful when the substrate is held constant; the benchmarks' own version drift
   (CVE-Bench v2.0→v2.1 changed a success condition) already breaks naive comparison.
2. **Substrate costs measurement fidelity.** gVisor intercepts syscalls in a userspace kernel;
   timing-sensitive and syscall-heavy workloads (fuzz-adjacent PoCs, sanitizer runs) see overhead
   that is not the agent's doing. Latency or throughput claims sourced from benchmark runs must
   state the substrate, or they are measuring the sandbox.
3. **Isolation enables benchmark scale.** Fleet-scale benchmarking (thousands of untrusted PoC
   runs) is only safe because *some* containment exists; the benchmarks inherit that safety silently.
   Capability results therefore embed an isolation assumption the paper rarely states.

## 42.3 Can either compensate for the other?

- **Compiler/toolchain:** no. Neither isolation nor capability is a codegen property.
- **Isolation:** compensates for nothing on the capability axis — a perfect sandbox around a weak
  agent still scores low; it only makes the weak agent safe to run.
- **Benchmarks:** compensate for nothing on the containment axis — a high score says the agent can
  exploit, not that its execution is bounded.
- **Together:** they compose. Isolation is the *precondition* for running capability benchmarks at
  scale on untrusted artifacts; capability benchmarks are a *probe* of isolation value only in the
  adversarial sense (an agent that escapes its sandbox is a finding about the substrate, not about
  the benchmark).

**Net:** report substrate alongside every capability score; pin substrate when comparing harnesses;
treat gVisor-class containment as infrastructure for running the benchmarks, and treat the benchmark
scores as capability telemetry — never as a containment guarantee, and vice versa.

## References

- CyberGym: arXiv 2506.02548 (ICLR 2026); 1,507 instances / 188 projects; zero-day discovery in open-ended runs.
- CVE-Bench: arXiv 2503.17332 (ICML 2025); 40 critical CVEs; grading criteria revised between v2.0 and v2.1.
- SEC-bench: arXiv 2506.11791 (NeurIPS 2025); PoC generation + patching; sanitizer-verified artifacts.
- gVisor project documentation (syscall interception, userspace kernel); UML and Kata/Firecracker for comparison.
- `[not-checked]` where a harness's exact substrate is not stated in the public record.
