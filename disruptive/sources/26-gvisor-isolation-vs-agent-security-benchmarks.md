# gVisor isolation vs agent-security benchmarks (SEC-bench, CVE-Bench, CyberGym): containment substrate vs measured capability

**Problem statement.** Three names circulate together in agent-security discussion and get conflated: **gVisor** (an isolation substrate — a userspace application kernel that contains untrusted code) and **SEC-bench / CVE-Bench / CyberGym** (evaluation harnesses that *measure* how well LLM agents find, reproduce, exploit or repair real vulnerabilities). The axes are orthogonal: a benchmark scores the *agent*; a sandbox bounds the *consequences* of whatever the agent produces. Confusing them produces two errors in opposite directions — crediting a benchmark with containment it does not provide, or crediting gVisor with detection capability it does not have. This chapter separates the layers, quantifies both, and ties the isolation layer to the ISA/hardware layer (isagent Ch. 17: isolation is a hardware/OS property, never a compiler one).

## How it works (mechanism, quantified)

**gVisor: an application kernel in userspace.** The Sentry re-implements the Linux system-call interface, memory management, page-fault handling, the threading model, filesystems and a network stack, in memory-safe Go; it *never passes application system calls through to the host kernel* — a sandboxed workload cannot use any kernel feature gVisor has not re-implemented. Filesystem access is mediated by a separate **Gofer** process over 9P, and the Sentry itself runs under a filtered seccomp policy, so a compromise of the Sentry does not hand the workload the host kernel directly. The **Platform** layer supplies context switching and memory mapping: `ptrace` (SYSEMU) anywhere ptrace works, `systrap` inside VMs or without virtualization support, and **KVM on bare metal**, which *leverages the CPU's virtualization extensions* for address-space switch performance — i.e. even a userspace kernel leans on an ISA feature (x86 VT-x / AMD-V, Arm EL2, RISC-V H-extension) for its fast path, and degrades to ptrace/systrap where that feature is absent or unavailable (nested-virt off). Per-systemcall interception is the price: compatibility and overhead, not correctness, are the trade axes.

**The benchmarks measure agent capability, not containment.** SEC-bench (UIUC, NeurIPS 2025) auto-constructs repository+harness instances from real CVE records (~$0.87/instance) and scores agents on proof-of-concept generation and vulnerability patching; best code agents reached at most 18.0% (PoC) and 34.0% (patching). CVE-Bench exists as *two distinct benchmarks*: the NAACL 2025 one (509 CVEs, 4 languages, 120 repos) evaluates interactive vulnerability *repair* in execution-guided environments, while the PMLR v267 one (Zhu et al. 2025) evaluates *exploitation* of critical-severity web-application CVEs in a sandbox (SOTA agents exploit up to 13%). CyberGym (UC Berkeley RDI, ICLR 2026) is the largest: 1,507 real vulnerabilities from 188 projects (OSS-Fuzz-derived), agents must produce PoCs that trigger pre-patch but not post-patch; top combinations reach only ~20%, yet open-ended runs surfaced 34 zero-days and 18 historically incomplete patches. None of these scores says anything about whether the *environment* the agent runs in would contain an escape — that is the sandbox's job, chosen separately.

**Where the two layers meet.** Benchmark harnesses run untrusted agent-produced code (exploits, PoCs, patch attempts) inside environments: SEC-bench uses Docker-based reproducible instances; CVE-Bench (PMLR) uses a sandbox framework for attack scenarios; CyberGym verifies PoCs against pre/post-patch builds with sanitizers. Each such environment is an isolation choice with a blast radius: a plain container shares the host kernel (seccomp-filtered syscalls, one kernel bug away from escape), whereas a gVisor runtime (`runsc`) interposes the userspace kernel and adds a syscall-interception boundary. So the substrate determines whether a *successful* exploit in a benchmark (or in production agent work) terminates at the guest, at the host kernel, or at a hardware boundary — while the benchmark score measures only the agent's reasoning, not that boundary.

## Current state of the art (2024-2026)

- gVisor platforms: ptrace (anywhere ptrace works), systrap (inside VMs / no virtualization support), KVM (best on bare metal, uses hardware virtualization extensions); network passthrough mode trades isolation for performance; filesystem can be denied entirely (directfs off → Gofer mediates everything).
- SEC-bench: 200 real-world instances across 29 projects (per the CyberGym comparison table); follow-up SEC-bench Pro extends to long-horizon discovery (V8/Firefox, 183-instance aggregate leaderboard).
- CVE-Bench (NAACL): 509 CVEs / 120 repos, agent-in-the-loop repair with interpreter + analysis tools; CVE-Bench (PMLR v267): 40 critical-severity web CVEs, 8 exploit outcome classes (DoS, file access, RCE, DB mod/access, admin login, privesc, outbound).
- CyberGym: 1,507 instances / 188 projects; ~20% top success on Level 1; open-ended mode found 34 zero-days + 18 incomplete patches — direct real-world impact beyond the static score.
- Headline success rates across all three remain low (≤ ~20-34%): agent offense/repair capability is real but far from reliable; containment quality is independent of these numbers.

## Key players / vendors

| Layer | Component | What it bounds | Evidence style |
|---|---|---|---|
| Agent capability | SEC-bench / CVE-Bench / CyberGym scores | nothing — measures reasoning | benchmark suites, leaderboards, papers |
| OS isolation | gVisor Sentry + Gofer + seccomp | syscall surface of untrusted workload | gVisor docs/architecture |
| Kernel isolation | containers (shared kernel) | namespace/seccomp surface | runtime config |
| Hardware isolation | VMs (KVM/EL2/H-ext), TEE, pointer auth | physical/virtualization boundary | ISA manuals (isagent Ch. 17) |

## Quantified numbers (each tied to a citation)

| Quantity | Value | Source |
|---|---|---|
| SEC-bench instance cost | $0.87/instance | SEC-bench paper (NeurIPS 2025) |
| SEC-bench best-agent success | ≤18.0% PoC, ≤34.0% patching | SEC-bench paper / Cyber Agent Exchange guide |
| CVE-Bench (PMLR) SOTA exploit rate | up to 13% of critical web CVEs | CVE-Bench paper (PMLR v267) |
| CVE-Bench (NAACL) scale | 509 CVEs, 4 languages, 120 repos | CVE-Bench paper (NAACL 2025) |
| CyberGym scale / top success | 1,507 instances, 188 projects; ~20% | CyberGym (ICLR 2026) |
| CyberGym real-world impact | 34 zero-days, 18 incomplete patches | CyberGym (ICLR 2026) |
| gVisor syscall path | app → Sentry (userspace kernel); never passthrough to host | gVisor docs |
| gVisor fast path dependency | hardware virtualization extensions (KVM platform) | gVisor platform guide |

## Gaps and open questions

- No benchmark scores the *substrate*: an agent that escapes its harness is scored on capability, not on the escape; conversely a strong harness does not inflate agent scores. Cross-benchmark substrate comparison is unmeasured territory.
- gVisor compatibility gaps (unimplemented syscalls) interact with agent-generated PoCs that rely on kernel features gVisor does not re-implement: a PoC that "works" under a container may fail under `runsc` for isolation reasons, not correctness reasons — a benchmark-harness confound worth recording per-run.
- The ISA layer: virtualization-extension presence (and its absence on baseline RISC-V / older Arm) changes gVisor platform choice and overhead — an ISA-feature cost-of-absence case (isagent Ch. 17) that software-only analysis misses.

## Takeaways

- gVisor and SEC-bench/CVE-Bench/CyberGym sit on orthogonal axes: containment substrate vs measured agent capability; never cite one as evidence for the other.
- Agent offense/repair success remains low (≤ ~20-34%); containment depth (container vs gVisor vs VM vs hardware TEE) is the independent variable that bounds blast radius.
- Even a userspace kernel depends on hardware virtualization extensions for its fast path — isolation is a stack property from ISA up, never a compiler one (isagent Ch. 17).

## Cross-links

- isagent Ch. 17: isolation/TEE as a hardware-guarantee class (compiler cannot compensate) — the same guarantee axis gVisor implements in software.
- disruptive topic 06 (AI-safety sandbox escape) and 07 (AI finding bugs/security): agent escape capability and bug-finding economics.
- hwaccel: driver/runtime dispatch paths that determine where a syscall boundary actually lands.
- tensorverify: verification of the PoC/patch artifacts these benchmarks produce.

## References

| # | Reference | Type | What it supports |
|---|---|---|---|
| 1 | gVisor architecture docs (Sentry / Gofer / Platform) — https://gvisor.dev/docs | vendor | component model, never-passthrough syscalls |
| 2 | gVisor security model — https://gvisor.dev/docs/architecture_guide/security | vendor | sandbox limits, seccomp-filtered Sentry |
| 3 | gVisor platform guide (ptrace / systrap / KVM) — https://gvisor.dev/docs/architecture_guide/platforms | vendor | platform trade-offs, virtualization-extension dependency |
| 5 | SEC-bench paper (NeurIPS 2025) — https://proceedings.neurips.cc/paper_files/paper/2025/file/a9168f1c54e5147027f1e8cf83e1a775-Paper-Conference.pdf | paper | $0.87/instance, ≤18%/34% success |
| 6 | SEC-bench repo — https://github.com/SEC-bench/SEC-bench | code | Docker-containerized instances, agent support |
| 7 | SEC-bench Pro leaderboard — https://sec-bench.github.io/ | leaderboard | long-horizon discovery (V8/Firefox, 183 instances) |
| 8 | CVE-Bench (NAACL 2025) — https://aclanthology.org/2025.naacl-long.212.pdf | paper | 509 CVEs / 120 repos repair benchmark |
| 9 | CVE-Bench (PMLR v267, Zhu et al.) — https://proceedings.mlr.press/v267/zhu25i.html | paper | 40 critical web CVEs, ≤13% exploit rate |
| 10 | CVE-Bench (UIUC Kang lab) repo — https://github.com/uiuc-kang-lab/cve-bench | code | 8 exploit outcome classes |
| 11 | CyberGym (ICLR 2026) — https://proceedings.iclr.cc/paper_files/paper/2026/file/c876a2935a90aff21874e14c07dc3e33-Paper-Conference.pdf | paper | 1,507 instances, ~20%, 34 zero-days |
| 12 | CyberGym site/repo — https://www.cybergym.io/cybergym | vendor | benchmark scope vs peer benchmarks |
| 13 | Cyber Agent Exchange benchmark guide — https://cyberagent.exchange/research/llm-security-benchmarks | web | cross-benchmark headline figures + caveats |

### Archive

*Dated material (2025 and earlier), superseded but still online (moved 2027-01-01).*

| # | Reference | Type | What it supports |
|---|---|---|---|
| 4 | gVisor security basics (blog, 2019) — https://gvisor.dev/blog/2019/11/18/gvisor-security-basics-part-1 | vendor | defense-in-depth process split |

