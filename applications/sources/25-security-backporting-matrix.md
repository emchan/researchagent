# The verification gap — bugs, backporting matrices, and the hardware affinity of software assurance

*Vendor-neutral synthesis of academic and primary-source findings to December 2026. This chapter is the rendered home for the security-backporting-matrix material; the discovery-side horizon scan lives in [disruptive](../disruptive/index.html) and the formal-verification layer in [tensorverify](../tensorverify/index.html).*

Software generation has become cheap and highly parallel; establishing that generated and legacy code is correct, secure, and safe to change has not. This chapter synthesises evidence from 2024–2026 on four linked questions: how the discovery and distribution of software bugs are changing; whether agentic auto-backporting reduces the remediation problem to verification; why verification requires a multi-generational test matrix rather than a single target machine; and how assurance workloads map onto dense CPUs, GPUs, IPUs/DPUs, and memory subsystems across x86-64, Arm, and RISC-V. Three conclusions recur. First, generation is no longer the rate-limiting step: discovery has become industrial while confirmation, patching, backporting, and regression testing remain human-bound. Second, a plausible patch is not a verified patch: even the strongest backporting systems leave a non-trivial residual, concentrated in structurally complex changes and cross-generation hardware behaviour. Third, the verification workload has a distinct hardware profile — dense many-core CPUs for test and fuzz throughput, high-clock cores for compile and elaboration tails, capacity-rich accelerators for model inference, an out-of-band IPU/DPU plane for uneditable policy, and abundant memory for snapshots and proof libraries.

**Evidence vocabulary.** Findings are differentiated as **reported** (published or primary source) <span class="tag tag-reported">reported</span>, **derived** (a calculation or synthesis from reported data) <span class="tag tag-estimate">estimate</span>, **judgment** (an interpretive position), or **gap** (known to be unverified) <span class="tag tag-unverified">unverified</span>. Quantitative claims should be read with their benchmark conditions attached; see [Appendix — evidence quality](#security-backporting-matrix) and the [references + evidence appendix](#references).

---

## 1. Introduction: the asymmetry between making and verifying

For most of software history, writing code was the expensive step and checking it a smaller, if still difficult, follow-on. That relationship has inverted. Code generation, test generation, and migration proposal now run at machine scale, while the work of confirming that a change is correct, secure, and compatible with the installed estate still depends heavily on human attention and on hardware that matches the systems being verified.

Three empirical developments frame the problem:

1. **Discovery has scaled.** LLM-driven and search-driven systems now find vulnerabilities in widely used code at a throughput that was not attainable through manual audit — both previously known bug classes and long-latent defects in core libraries and kernels. The discovery-side mechanics (fuzzing, harness generation, frontier-lab pipelines) are catalogued in [08 — finding security bugs](#security-bugs) and the [disruptive horizon scan](../disruptive/index.html).
2. **Defect distributions are shifting.** AI-attributed code is large-scale, repetitive, and concentrated in glue code, tests, and boilerplate — but several large studies find elevated vulnerability rates, recurring insecure templates, and supply-chain hazards in AI-generated code. The direction of the effect is clearer than its precise magnitude.
3. **The installed base cannot be rewritten.** Critical systems in aviation, finance, utilities, and government continue to run decades-old binaries on older hardware and operating systems. An assurance method that only covers current-generation, freshly built software does not cover the systems that matter most.

The resulting **verification gap** is a capacity and evidence gap, not merely a model-capability gap. It has three consequences that organise this chapter. First, the residual bottleneck after auto-backporting is not generating a candidate patch but *proving it on the target stack*. Second, the target stack is not one machine: instruction-set features, compiler flags, microcode, mitigations, errata, and snapshots all vary across hardware generations and can change whether a patch works. Third, different verification jobs have different hardware affinities: they are not all solved by adding the same accelerator.

### 1.1 Key findings

- **Discovery is industrial; assurance is not.** Benchmarks and competitions demonstrate machine-scale finding and patching of real vulnerabilities, but confirmation, reproduction, regression testing, and backport validation still dominate effort and cost.
- **Agentic backporting is now credible.** Research systems report 70–95% resolve rates on benchmark tasks, with one production system reporting thousands of validated backports. Success rates fall sharply on structurally complex or cross-version changes.
- **Applying a fix costs milliseconds; proving it costs seconds to minutes — per configuration.** Patch-application checks run in 2–8 ms, while a patched build (~10 s) plus its test suite (~15 s) plus an unpatched control dominate the per-cell cost [47]; the matrix (§3.5) multiplies that by every cell.
- **Verification is a matrix, not a row.** A patch proven on one CPU generation and microcode level is not proven on another. The matrix dimensions include CPU generation and stepping, ISA feature paths, compiler flags and binary variants, microcode and mitigation level, errata, OS and userspace, and timing.
- **Verification is not one job.** Exhaustive testing, formal proof, lighter formal methods, independent model audit, runtime attestation, and capability benchmarking produce different evidence and have different trust roots. Substituting one for another is a category error.
- **Hardware affinity is specific.** Dense many-core CPUs fit short, parallel test and fuzzing jobs; high-clock cores fit compilation and elaboration tails; capacity-rich accelerators fit model inference; IPUs/DPUs fit uneditable policy and credential isolation; memory capacity fits proof libraries, corpora, KV caches, and warm snapshot pools.
- **Architecture neutrality is achievable.** x86-64, Arm, and RISC-V differ in legacy-binary compatibility, feature-path behaviour, memory tagging, the maturity of confidential computing, and ecosystem depth, but the assurance architecture can be expressed in generic capability terms and mapped onto any of the three.

### 1.2 Scope and evidence conventions

This chapter is a synthesis, not a systematic review. Sources are peer-reviewed papers, preprints, benchmark reports, open-source project records, government and standards documents, and primary incident disclosures. Where a claim rests on a single study, a vendor-reported benchmark, or an unreviewed industry compilation, the text says so. This is the same board-variance discipline this project applies across [19 — cross-project implications](#cross-project-implications): every score carries its harness, substrate, and date.

---

## 2. Bugs: industrial discovery and a shifting defect distribution

### 2.1 Discovery at machine scale

The 2024–2026 literature marks a step change in autonomous vulnerability discovery and patching.

- **Competition-scale autonomous systems.** An AI Cyber Challenge finalist system autonomously discovered 28 vulnerabilities — including six previously unknown zero-days — in real open-source C and Java projects and patched 14 of them [10]. This is a demonstration of end-to-end discovery-to-patch capability, not a general reliability rate.
- **Large-scale real-world benchmarks.** CyberGym evaluates agents on 1,507 real-world vulnerabilities across 188 software projects. Even the strongest agent–model combinations in the original evaluation reached roughly 20% proof-of-concept reproduction success, while the benchmark itself produced 34 zero-days and 18 previously incomplete patches [6]. The gap between *finding* a bug and *demonstrating* it is a recurring theme — the same "detection scales, verification does not" insight recorded in [08 — security bugs](#security-bugs).
- **Fuzzing and harness generation.** Fuzz4All used LLMs as input-generation and mutation engines across six input languages and found 98 bugs in widely used systems, 64 confirmed as previously unknown [7]. A 2025–2026 empirical study of LLM harness generation across 243 OSS-Fuzz projects improved three-shot harness success to roughly 87% for C and 81% for C++, with more than 75% of generated harnesses increasing target-function coverage and 15 new vulnerabilities identified across 11 projects [8]. Orion reduced human effort across fuzzing workflow stages by 46–204× and found two previously unknown vulnerabilities in a widely used library [9].
- **Discovery outside research labs.** A widely reported January 2026 analysis claimed that AI-assisted review found all twelve of twelve OpenSSL vulnerabilities in a release cycle [30]. Industry accounts and subsequent discussion indicate that discovery throughput is rising faster than remediation capacity; the precise attribution and counting vary by report.
- **The remediation tail.** Industry telemetry on vulnerability management reports mean times to remediate in the tens of days (about 55 days in one 2026 dataset) [28], and the U.S. CISA Known Exploited Vulnerabilities catalogue contains a large backlog of older vulnerabilities, with roughly 46% from before 2021 [29]. Faster finding into a slow remediation pipeline produces queue growth, not risk reduction.
- **The vendor index agrees: the gap is widening on every measured axis.** HeroDevs' 2026 DRIFT Index™ (vendor annual report, January–October window; the vendor is a CVE Numbering Authority that sells support for end-of-life frameworks — see Appendix A for the caveat) reports all nine of its indicators moving toward a wider gap, led by critical CVEs at 9,736 versus 3,428 in the same months of 2025 (+184%), total CVE volume at 2.3× the prior year, and CVEs mapping to open-source packages growing 4.2× [40]. The median interval from CVE ID reservation to publication fell to 11 days (from 18 in 2025 and 41 in 2022), while confirmed-exploited CVEs rose 48% to 204 [40]. The end-of-life tail is where the gap concentrates: 120 of 162 sampled CVEs across eight widely used frameworks (nearly 3 in 4) also affected a version line already unsupported when the CVE was published; 287 popular packages carry an unfixed CVE with no release in more than a year; more than 1 in 4 of 15,774 scanned enterprise sites run an unsupported front-end framework; and about 9 in 10 Spring package releases depend on versions with no upstream open-source fixes [40]. Cross-ecosystem propagation is accelerating too — one Brotli decoder bug appeared in Python, Go, Java, Ruby, Rust, Elixir, Dart, npm, and NuGet packages within a week, where a 2025 request-smuggling wave took weeks to spread [40]. Sonatype reports 36,500+ open-source CVEs ingested in 2026 (337% more than in all of 2025) and the Axios maintainers 12.6× more valid security reports year over year [40]; as Brian Fox (Sonatype) put it in the same report, "today, finding a vulnerability is the easy part." These are vendor-reported figures layered on NVD, CISA KEV, and OSV/deps.dev inputs — directionally consistent with the independent evidence above, not independently re-derived here.

The immediate conclusion is that **discovery is no longer the scarce step**. The scarce steps are reproduction, confirmation, test construction, patching across versions, and production-grade validation.

### 2.2 AI-generated code changes the defect distribution

The question "is AI-generated code more vulnerable?" has no single number. The evidence instead points to structural shifts.

<div class="tablewrap scrollmax freeze-first">
| Study | Corpus | Reported finding | Caveat |
|---|---|---|---|
| Schreiber & Tippe, 2025 [12] | 7,703 files explicitly attributed to AI coding tools on public GitHub; CodeQL analysis | 12.1% of files contained at least one CWE-mapped finding; 87.9% had no identifiable CWE; Python had higher rates than JavaScript/TypeScript | Attribution is inferred from tool usage; static analysis only; 39% of collected files were documentation-generation outputs |
| Cotroneo, Improta & Liguori, 2025 [13] | Over 500,000 Python and Java samples; AI-generated vs human-written | AI code was simpler and more repetitive, with more unused constructs and hardcoded debugging; human code had more maintainability issues; AI code contained more high-risk vulnerabilities | Three specific models; corpus construction affects generality |
| Wang et al., 2025 [14] | Commits from 1,000 GitHub repositories (2022–2025) and 7,000+ CVE-linked changes | AI code concentrated in glue, tests, refactoring, and boilerplate; some CWE families over-represented; near-identical insecure templates recur across unrelated projects; shallow review lets AI-introduced defects persist and spread | Detection pipeline infers AI authorship; observational design |
| Li & Gao, 2025 [15] | Prompted code from multiple LLMs across supply-chain threat categories | LLM code generation carries persistent supply-chain risks, including fabricated or outdated external components and CI configuration hazards | Prompt-based study; threat taxonomy may evolve |
</div>

Several implications follow:

1. **Review is now the gate.** The "AI Code in the Wild" findings suggest that humans still act as security gatekeepers for core logic and security-critical configuration, but that AI introduces high-throughput changes faster than shallow review can absorb [14]. When review is shallow, defects persist longer and spread across files and repositories.
2. **Recurring templates are a population-level risk.** Unlike human mistakes, which may be idiosyncratic, model-generated insecure patterns can repeat across unrelated projects because they originate from shared models [14]. This makes template-level detection and systematic test generation unusually valuable.
3. **Supply-chain trust matters as much as code correctness.** Generated code can depend on nonexistent, outdated, or hijackable packages and can carry risky CI configuration. The finding of package-hallucination rates in the tens of percent on package-name prompts [15] makes dependency provenance and release integrity part of the verification problem — the same supply-chain trust theme that [disruptive ch19](../disruptive/index.html) tracks for silicon.

### 2.3 From code similarity to executable evidence

An important finding from security patch research is that **textual or structural similarity to a reference patch is a poor proxy for correctness**. In an OSS-Fuzz study of LLM agents fixing real vulnerabilities, patches with high similarity to reference fixes still failed the exploit input; the authors conclude that patch correctness must be judged by dynamic attributes such as test execution, not by similarity metrics [11].

This is the pivot point for the rest of the chapter. Once candidate generation is cheap, the arbiter must be executable evidence: does the patch block the exploit, and does it preserve intended behaviour, on the actual target configuration? That question leads directly to backporting and the multi-generational verification matrix — and it is the same "a passing benchmark is not a correct patch" boundary drawn in [08 — security bugs](#security-bugs) and [14 — verification scoring](#verification-scoring).

---

### 2.4 Exploitation pressure as a measured proxy

Median time from CVE publication to inclusion in the U.S. CISA Known Exploited
Vulnerabilities catalog **fell from 8.5 to 5.0 days** (mean 61.0 → 28.5 days)
[41, 29]. This metric is a *proxy for observed exploitation reporting and
prioritisation pressure*: it records when the community judges an issue worth
cataloguing as exploited, not the true discovery-to-exploit interval, which is
unobservable. Read as a proxy, it says the window between disclosure and active
exploitation pressure is compressing while remediation capacity stays
human-bound (§1.1).

## 3. Backporting: from agent-generated patches to verified backports

Patch backporting — adapting a mainline fix to older branches — is a long-standing maintenance burden, especially for the Linux kernel and enterprise dependencies. This section is the **security backporting matrix**: the systems that produce backports, the benchmarks that measure them, and the hardware-generation matrix that decides whether a backport is actually verified. The lifecycle economics (who does the backporting, the concentration risk, the deployed tail as attack surface) are documented in the [applications README — bug lifecycle](../applications/index.html); this chapter supplies the verification-matrix design.

### 3.1 Auto-backporting is now an agent task

Three research systems and benchmarks define the current state of the art.

**PortGPT.** PortGPT is an LLM-agent that uses code-access tools, Git-history summaries, and compiler feedback to port patches end to end. It reports an 89.15% success rate on an existing backport dataset of 1,815 cases and 62.33% on a separate dataset of 146 complex cases, and nine of its contributed backport patches were merged into the Linux kernel [1]. The drop from ~89% to ~62% on complex cases is as important as the headline.

**BackportBench.** BackportBench provides 202 patch-backporting problems from PyPI, Maven, and npm, each with an executable Docker environment and test cases. It evaluates traditional porting methods and LLM-based techniques, finding that agentic methods outperform traditional patch porting, especially where logical and structural changes are required, while performance varies across languages [2]. In the evaluation used by VeriPort, the strongest generic agent baseline solved about 70.8% of the 128 non-Maven tasks [2, 3].

**VeriPort.** VeriPort reframes backporting as a chain of evidence: it researches the advisory and version range, generates a proof-of-concept (PoC) oracle and a regression oracle, isolates the security fix, adapts it across affected versions, and accepts a backport only when the PoC is blocked and the regression suite passes [3]. It reports resolving 95.3% of 128 BackportBench tasks across all ten runs — 22.7 percentage points above the best generic baseline — and reports deployment on 169 high- and critical-severity CVEs with more than 5,000 verified backported patches. The same deployment found 2,100 versions incorrectly reported as affected and 127 previously unidentified vulnerable versions across 92 advisories; 23 advisories were corrected upstream by removing 387 versions and adding 81 [3].

VeriPort's ablation is one of the clearest pieces of evidence in the literature for why verification is the product: removing both the PoC and regression oracles lowered pass@1 by 9.8 percentage points, and the PoC oracle contributed more than the regression oracle; the full system spent about 229 additional seconds per advisory on verification [3]. The authors also note the risk of training-data contamination for known open-source fixes, and introduce a fresh benchmark (CVEPatchBench, 393 npm tasks) to mitigate it [3].

<div class="tablewrap scrollmax freeze-first">
| System or benchmark | Venue / status | Dataset | Headline result | Key caveat |
|---|---|---|---|---|
| PortGPT [1] | IEEE S&P 2026; code and dataset public | 1,815 existing backport cases; 146 complex cases | 89.15% on existing cases; 62.33% on complex cases; 9 merged kernel patches | Evaluation is patch-port success; not production assurance across hardware generations |
| BackportBench [2] | arXiv 2025; code and data public | 202 tasks: PyPI, Maven, npm; executable environments | Agentic methods beat traditional porting; language-dependent results | Benchmark, not an assurance system |
| VeriPort [3] | arXiv 2026; paper and benchmark; no public end-to-end code found at time of writing | 128 non-Maven BackportBench tasks; 393 npm CVEPatchBench tasks; production deployment | 95.3% resolve across ten runs; +22.7 pp over best generic baseline; 5,000+ verified patches | Single-vendor production deployment; benchmark contamination caveat acknowledged |
| Porting Benchmark [4] | ASE 2026; 1,234 cases; artifact restricted | Cross-version, cross-branch, cross-repository cases; 45-case dynamic subset | Aligned evaluation changes rankings; best commit-level success falls from 85.2% (Type-I) to 24.0% (Type-IV) | Dynamic subset is small |
| CoEvoBench [5] | arXiv 2026; kernel driver adaptation | 316 tasks, 202 commits, 268 modules, kernel v6.19–v7.2 | Direct generation with an open model reached 41.0% exact agreement on build-breaking tasks, 3.3% on build-compatible tasks | Evaluates driver adaptation, not security patch correctness per se |
</div>

### 3.2 Why high porting rates do not close the problem

Three findings explain why even 90–95% patch generation is not the finish line.

**First, failures concentrate where the difficulty is.** Porting Benchmark evaluates five tools under a common protocol and finds that performance degrades sharply on structurally complex patches: the best commit-level success rate falls from 85.2% on Type-I patches to 24.0% on Type-IV patches. It identifies four recurring root causes: missing target API awareness, cross-version semantic mismatch, non-local dependency propagation failure, and patch construction or localisation failure [4]. Its dynamically validated subset further shows that reference-based exact-match scores can under-credit harder adaptations, while executable validation reveals residual integration failures that static agreement misses [4].

**Second, compile compatibility is not behavioural correctness.** CoEvoBench separates build-breaking from build-compatible driver adaptations. Even on build-breaking tasks — where the old driver fails to compile — direct generation with an open-weight model achieved strict reference agreement on 41.0%; on build-compatible tasks, where the old usage still builds and the change is subtler, strict agreement fell to 3.3% [5]. A system that compiles is not necessarily one whose semantics match the developer's intent.

**Third, the residual is exactly the part that matters in critical systems.** If 5% of backports are wrong, then at fleet scale the wrong ones are not noise — they are potential outages or exploitable regressions. The argument for a verification-heavy workflow is therefore not that generation is untrustworthy in general, but that the *marginal* wrong patch is catastrophic and indistinguishable from the right ones without execution evidence.

### 3.3 Why the target stack is not one machine

The core claim of this section is that a backport proven on one machine configuration is not proven for a heterogeneous installed base. The following dimensions are known to change behaviour across hardware generations:

1. **Instruction-set feature coverage.** SIMD paths differ across x86-64 generations (e.g., AVX2, AVX-512, AVX10), Arm implementations (e.g., NEON, SVE/SVE2), and RISC-V vector extensions (RVV). Runtime dispatch (CPUID and IFUNC-like resolvers) chooses paths at startup. Feature-detection bugs can silently skip or misroute an entire code path. Examples include a TLS library bug where CPUID/XCR0 masking prevented vector paths from being selected [35] and a linear-algebra library that misidentified a newer x86-64 part as an older core type and crashed until the core type was forced [34]. The cross-ISA feature equivalences (NEON ↔ SVE ↔ RVV ↔ matrix paths) are mapped in [isagent](../isagent/index.html).
2. **Compiler flags and binary variants.** `-march` targets such as x86-64-v2, v3, or v4, `-march=native`, and IFUNC resolvers produce different binaries from the same source. A library routine selected at startup can fault when the process lands on a CPU without the expected vector width — an x86 example is a standard-library string routine that faults on processors without AVX-512 support [34, 35].
3. **Microcode and mitigation level.** Microcode updates can change behaviour or even disable architectural features on some parts [36]. Speculative-execution mitigations differ across generations and can change timing and instruction behaviour. A test that passes under one mitigation set may fail under another.
4. **Errata and stepping.** Errata are permanent properties of a silicon stepping; some bugs reproduce only on the affected stepping. Microprocessor errata have been catalogued at scale and proposed as test stimuli for design validation (RemembERR) [37]. For software verification, stepping-specific errata mean that "works on our lab machine" is not evidence for the field.
5. **OS, kernel, compiler, and userspace versions.** System calls, kernel mitigations, C library versions, and build tools interact with the hardware dimensions above. The support window of an operating system and the lifetime of the hardware frequently differ.
6. **Timing and side-channel behaviour.** Per-generation mitigation and microarchitectural differences shift timing; constant-time test suites must run per generation. Side-channel exposure is not a single binary property of source code.
7. **Virtualisation and snapshot restore.** VM and microVM snapshots preserve memory and register state from one configuration. Restoring across CPU models, ISA feature sets, or microcode levels can fault. Snapshot systems have assumed a uniform CPU model and microcode; practical failures include checkpoint-restore SIGILL when vector state is restored on a host without that vector extension [33] and CPUID-cached code-path assumptions in snapshot-portability work [32]. Accelerator state and in-flight I/O are generally not captured by CPU checkpoint mechanisms, and there is no portable checkpoint format across all hypervisors and hardware. The substrate trade-offs (runc vs gVisor vs Firecracker/Kata) that decide how much isolation a given job buys are quantified in [20 — isolation substrate choice](#isolation-substrate-choice).

Table 3 turns these dimensions into a test-matrix design.

<div class="tablewrap scrollmax freeze-first">
| Matrix dimension | What changes across rows | Example failure or evidence class | Minimum evidence |
|---|---|---|---|
| CPU generation and stepping | Microarchitecture, errata, supported ISA extensions, performance | Errata-specific and stepping-specific reproductions | Execution on the affected silicon |
| ISA feature path | AVX2 vs AVX-512 vs AVX10; NEON vs SVE/SVE2; scalar vs RVV | CPUID/XCR0 masking; IFUNC dispatch to unsupported routine [34, 35] | Forced-feature and native runs; feature-detection tests |
| Compiler flags and binary variants | `-march` level, `-march=native`, IFUNC, LTO, PGO | Vector path selected at startup faults on older target | Build matrix × execution matrix |
| Microcode and mitigation level | Microcode revision, speculative-execution mitigations, feature fuses | Behaviour or feature availability changes with microcode [36] | Recorded microcode/firmware state in evidence ledger |
| Errata and stepping | Permanent silicon bugs and their workarounds | Errata as test stimulus; stepping-specific repro [37] | Model/stepping-tagged runs |
| OS, kernel, and userspace | Syscall surface, C library, compiler runtime | Security patch applies but interacts with OS mitigation state | Release × kernel × userspace rows |
| Timing and side channels | Mitigation timing, cache behaviour, frequency behaviour | Constant-time tests pass on one generation, fail on another | Per-generation timing/side-channel suites |
| Virtualisation and snapshots | Snapshot compatibility, device model, register state | Restore across lacking ISA or CPUID mismatch faults [32, 33] | Snapshot restore tests on every target row |
</div>

### 3.4 The matrix as the unit of verification

The practical consequence is that **the matrix row — not the patch — is the unit of verified evidence**. A verified backport should carry a record of the exact configurations on which it was tested: CPU model and stepping, microcode or firmware level, ISA features enabled, compiler flags for each artifact, OS and kernel version, mitigation settings, and the tests run.

This has an architectural implication that recurs in §5: a verification farm must retain or emulate older generations rather than assuming the newest fleet is representative. Emulation can help with functional coverage, but it does not reproduce errata, timing, microcode-mediated behaviour, or real silicon bugs. That is why a realistic backtest cell contains both high-throughput current-generation dense nodes and a smaller set of retained older-generation machines matched to the customer's deployed estate. It also explains why a single homogeneous cluster — however large — is structurally unable to provide field-relevant assurance for a mixed estate. This is the hardware-side counterpart of the [evolution](../evolution/index.html) subproject's argument that the deployed tail, not the frontier, is where assurance cost concentrates.

---

### 3.5 A workload model: B ≈ P_vuln × N_vuln

The matrix of §3.4 can be sized illustratively. Let **P_vuln** be the *average*
total proof executions per vulnerability across its supported backports —
decomposed as *release lines × CPU generations × OS releases × compiler flags ×
microcode levels × 3 gates*, where the three gates are **build**, **regression**,
and **re-attack** (§4.1). Let **N_vuln** be the number of vulnerabilities
requiring backport work in the period, and **B** the total proof executions.
Then **B ≈ P_vuln × N_vuln**; for heterogeneous workloads the exact form is
B = Σᵢ Pᵢ over the period's vulnerabilities, and the product form should be
labelled as the average-workload approximation it is.

**Illustrative full-Cartesian example (before pruning):** 3 release lines × 5
CPU generations × 4 OS releases × 3 compiler configurations × 2 microcode
profiles = **360 configuration cells**; × 3 gates = **1,080 proof executions per
representative vulnerability**. This is an upper bound — unsupported and
redundant configurations are pruned before execution, and N_vuln is a pressure
indicator (critical-CVE growth, §1.1), not a direct count of backport
obligations. The model is *illustrative*, not measured.

**Counts are not costs.** B counts executions; converting it to money requires a
separate model: *cost per completed backport = (measured compute + storage +
orchestration + review costs, in currency) ÷ completed backports* (§6.4). Flat
per-execution rates that ignore setup, storage, human review, and reruns are not
defensible.

## 4. Verification is not one thing: a taxonomy and the gap

### 4.1 Six distinct jobs

The word "verification" is used for at least six different activities in security and software engineering. They produce different evidence, have different false-positive/false-negative profiles, and rely on different hardware. This taxonomy is the applications-side mirror of the [14 — verification scoring](#verification-scoring) evidence classes and the [tensorverify](../tensorverify/index.html) formal-verification layer.

<div class="tablewrap scrollmax freeze-first">
| Meaning | Claim established | Typical evidence | Hardware and trust profile | Dominant failure mode |
|---|---|---|---|---|
| 1. Regression / exhaustive testing | The code passes the tested behaviours across the sampled matrix | Executed test suites, PoC oracles, regression oracles, matrix coverage | Dense many-core CPUs, large memory and storage; hardware-matched target nodes | Coverage gaps; tests that encode the bug or miss the exploit path |
| 2. Formal verification / machine-checked proof | A theorem about a model of the code holds and has been checked by a trusted kernel | Proof script, kernel check, proof artifact | Commodity CPUs with many cores and RAM; trust root is the small kernel checker, not the accelerator | Statement mismatch; proof about a model rather than the artifact; unproved axioms; unchecked native code |
| 3. Lighter formal methods | Bounded properties hold under a model (model checking, symbolic execution, abstract interpretation) | Solver traces, invariants, coverage bounds | CPU cores and RAM, branch-heavy and memory-heavy | State-space or abstraction gaps |
| 4. Independent LLM audit | A semantically independent reviewer finds no defect after red-teaming the diff | Separate model/harness, critique notes, suggested tests | Inference accelerator or in-socket matrix engine; independence depends on model and hardware separation | Correlated errors; non-determinism; prompt-injected or rewritten policy |
| 5. Runtime attestation | The environment running the code is the one expected, with a verifiable identity | Hardware quote, measured boot, attestation report, signed policy | CPU root of trust and platform firmware; off-host verifier | Trust in firmware/microcode; side channels; attestation ≠ code correctness |
| 6. Capability benchmarks | A system scores X on a benchmark under stated conditions | Benchmark harness, pinned substrate, attempt logs | Workload-dependent; inference throughput for LLM benchmarks; CPU/GPU mix | Contamination, harness overfitting, unpinned substrate, leaderboard gaming |
</div>

Two further activities cut across the six: **supply-chain integrity** (provenance, SBOMs, signatures, reproducible builds) and **hardware/RTL verification** (formal and simulation-based checking of the hardware itself). Neither substitutes for the six above; both change the trust chain. The RTL/hardware-verification side is owned by [06 — hardware design](#hardware-design) and [aihw](../aihw/index.html).

### 4.2 Formal proof: kernel checking is necessary but not sufficient

The 2026 Lean 4 trust-profile audit surveyed 32 hardware-proof works and audited twelve projects by replaying 14,294 theorems through the Lean kernel. It found that 86.6% of theorems were checked by the kernel alone, with most of the remainder relying on documented native evaluation. However, it also found a generated assertion advertised as proved that was admitted, an inconsistent axiom, and continuous integration that checked an empty file; no audited project's headline result was both kernel-checked and about the hardware artifact itself [18]. The study's conclusion transfers directly to software proofs: a successful build is not the same as a proof about the deployed artifact, and the trust boundary of the toolchain must be stated explicitly.

CircuitProver illustrates the constructive side: an agentic Lean 4 framework for parameterised hardware designs that proves all 63 benchmark tasks, while a vanilla agent solves 92.1% and needs about twice as many proof rounds; accumulating reusable proof libraries reduces proof length by 16.3% and verification time by 23.2% [17]. The architecture is instructive: the model proposes proof steps; a small CPU-resident checker validates them; reusable libraries compound.

The hardware implication is precise. Proof **generation** is inference-like work that can use accelerators or CPU matrix engines. Proof **checking** is a mostly serial, memory-heavy, branchy task that runs well on CPUs; and the **trust root** is the small kernel checker. The accelerator may propose proofs but must never be the arbiter of their validity. This is the same "compilation + correctness + speedup tests do not prove memory ordering, race freedom, or numerical bounds for all inputs" boundary that [tensorverify](../tensorverify/index.html) documents for generated kernels.

### 4.3 Independent LLM audit and the policy-integrity problem

LLM audit is useful precisely because it brings a different semantic prior to a diff. But independence is not binary: two model audits sharing the same base model, the same harness, or the same host are less independent than two audits that differ in model family, tooling, and execution domain. A second model on separate silicon — an in-socket matrix engine on the host versus an inference accelerator in a separate trust domain — is a stronger design than two prompts on the same service.

Autonomy also creates a new policy surface. A 2026 study of permission-prompt designs across ten agent systems showed that an answer to one permission prompt can rewrite the policy that later prompts are checked against, allowing a remote service to delete an operator's deny rule and read protected files even inside a strict sandbox; the authors prove tight bounds that predict survival of operator restrictions across thirteen permission designs and find that only two of 2,227 surveyed marketplace plugins send policy updates [16]. The design lesson is that **a runtime which cannot tell who authored a policy rule must reject deletions of existing deny rules**; recording rule provenance allows safe delegation. This is a concrete instance of the broader theme that assurance depends on where policy and identity live, not only on model quality — the containment argument developed in [21 — sandbox escape](#sandbox-escape-discussion).

### 4.4 The gap in one sentence

Each of the six verification activities exists today, but they are fragmented across tools, teams, and trust domains. The gap is the absence of a single evidence chain that ties a model's proposal to an execution on the target hardware, a policy it cannot rewrite, and a signed record an auditor can check. The next section explains why this gap has a hardware shape.

---

### 4.5 When verification fails: three documented cases

Each case below is drawn from primary sources and illustrates a *different*
verification gap; none is presented as evidence that any particular test suite
passed or failed.

<div class="tablewrap scrollmax freeze-first">
| Case | Mechanism | Verification gap illustrated |
|---|---|---|
| CVE-2021-4440 (2024) | A security-mitigation backport to a stable-LTS kernel branch (merged in 5.10.215) applied cleanly in diff context, but under a paravirtualisation configuration the patched path was runtime-patched away — silently turning the mitigation into a no-op. Fixed in 5.10.218 after an external report; multiple downstream distributions affected [42, 46]. | **Compatibility × re-attack:** a patch can be syntactically correct and behaviourally inert on one configuration. Diff review cannot see this; only execution on the target configuration can. |
| CVE-2024-6387 (2024) | A regression of a 2006 signal-handler race condition, introduced in 2020 by a logging-infrastructure commit that removed an async-signal-safety guard from the SIGALRM path; latent for nearly four years, disclosed July 2024 as unauthenticated remote code execution as root [43, 46]. | **Functional backtesting (regression):** a change unrelated to security silently undid a prior fix. Nothing re-ran the old proof after the change; the regression was undetected until disclosure. |
| CVE-2014-7169 (2014) | The initial patch for CVE-2014-6271 was incomplete; an independent researcher demonstrated a bypass **the same day** using a different pattern, and vendor documentation later confirmed the initial fix did not remove the vulnerable functionality [44, 45, 46]. | **Security backtesting (re-attack):** the fix covered the reported path but not the variant space. Tests of the reported behaviour stayed green; re-attack of the fix itself was the missing gate. |

</div>

The common structure: in each case the vulnerability was known and the fix
existed; what was missing was proof that the fix held on the configurations that
matter. Discovery was not the constraint — verification was.

## 5. Hardware affinity: dense CPUs, GPUs, IPUs/DPUs, memory, and architecture choice

### 5.1 A workload-to-hardware map

Assurance workloads do not share one bottleneck. Table 5 maps each major job to its dominant bottleneck and hardware affinity in generic terms. The mechanism-level detail behind each affinity lives in [aihw](../aihw/index.html) (hardware mechanisms and targets), [hwaccel](../hwaccel/index.html) (kernel/backend acceleration), and [llm](../llm/index.html) (the model architectures behind the inference jobs).

<div class="tablewrap scrollmax freeze-first">
| Workload | Character | Dominant bottleneck | Primary affinity | Secondary / notes |
|---|---|---|---|---|
| Compilation and build matrix | Many independent compile/link jobs across flags and releases; bursty, restartable | Single-thread compile and linker latency; parallel job count | High-clock CPU cores | Dense cores multiply throughput; memory bandwidth and storage help |
| Test execution and backtest matrix | Thousands of short-lived VMs/containers across OS versions and hardware generations | Core count, storage IOPS, snapshot restore, memory per sandbox | Dense many-core CPUs | Retained older-generation nodes for field-matching rows; fast local storage |
| Fuzz testing | Coverage-guided fork-server fuzzing and corpus minimisation | Fork/exec and syscall throughput; coverage bookkeeping | Dense many-core CPUs | Harness generation is model inference; accelerator optional |
| LLM audit, test generation, patch proposal | Batch-tolerant reading of long contexts and generating diffs/tests | Memory capacity and bandwidth for context + KV cache; decode throughput; tokens per dollar and per joule | Capacity-rich inference accelerators (low-power PCIe cards or GPUs) | Small models can run on in-socket matrix engines; measure before committing |
| Formal proof generation and checking | Model proposes proofs; kernel checks them; large libraries elaborate | Checking: RAM capacity and cores; generation: inference | Dense CPUs for checking; accelerators for generation | Trust root is the small CPU kernel checker |
| Patch reverse-engineering and backport audit | Mixed LLM read pass plus deterministic diff/test passes | Alternates inference and CPU test throughput | Accelerator plus dense CPU farm | Output feeds the backtest matrix |
| Containment / isolation overhead | Encrypted memory, per-sandbox memory, syscall interception, policy checks | Per-sandbox memory and CPU cycles | Dense CPUs absorb fixed cost; off-host IPU/DPU for policy | Measure overhead per workload class |
| Memory capacity and snapshot pool | Proof libraries, corpora, KV cache; retained VM/microVM snapshots | DRAM capacity and bandwidth; restore latency | High-capacity memory per socket; pooled expansion | CXL pooling is a roadmap tier, not a deployed assumption |
| Training / fine-tuning | Frontier FLOPS and scale-out networking | Accelerator compute and interconnect | High-power training GPUs | Not required for a verification farm; deliberately out of scope |
</div>

*Table 5. Workload affinities for software assurance. "Dense CPU" means a throughput-oriented many-core design; "high-clock CPU" means a latency-oriented core design; "accelerator" covers PCIe inference cards, GPUs, or in-socket matrix engines.*

### 5.2 Dense versus high-clock CPUs

Verification is dominated by two CPU motifs that coexist in a mixed cell.

**Throughput cores for the matrix.** Test execution, fuzzing, container spawning, and proof-library checking consist of thousands of short, independent tasks. Here total core count, memory capacity, and per-watt job throughput matter more than per-core clock. Dense many-core CPUs — whether built from throughput-oriented cores or from high core counts in a conventional design — reduce the cost of a matrix row. This is also why the containment tax (memory encryption, per-sandbox memory, syscall interception) is better absorbed by high core density than by a few fast cores: the tax is paid per sandbox or per page, not per instruction.

**High-clock cores for the tails.** Compilation and link steps have latency-sensitive tails; proof elaboration and large single-threaded analysis also benefit from high clock and strong single-thread caches. A build farm made only of low-clock throughput cores will often lose more on linker tails than it gains on job count. The practical design is heterogeneous: a smaller pool of high-clock cores for compile and elaboration, plus a dense farm for test and fuzz throughput.

**Cache and bandwidth isolation.** A verification cell should be able to share a floor with latency-sensitive services. Hardware cache and memory-bandwidth partitioning (resizable cache allocation and memory-bandwidth monitoring/control features available on some server CPU designs) make co-tenancy safer and more predictable. This is a generic CPU capability, present to differing degrees on x86-64 and Arm server platforms and emerging on RISC-V.

**The x86-64, Arm, RISC-V lens.** All three architectures can host dense many-core designs and high-clock designs. The practical difference is less about theoretical core scalability than about legacy binary compatibility, the maturity of confidential-computing features, memory tagging, and the depth of the server software ecosystem (see §5.7).

### 5.3 The GPU and accelerator question

The models used in security work — code auditors, test generators, patch proposers, proof generators — are typically **decode-bound and capacity-bound** in the batch sizes relevant to a verification cell. Long repository contexts and KV caches consume memory capacity and bandwidth; throughput per watt and per dollar depends on batch size and on-chip memory. Three conclusions follow.

1. **Memory capacity matters more than peak training FLOPS.** A low-power PCIe inference card with a large on-card memory can serve audit and generation workloads inside the cell's power and cooling envelope. A high-power training GPU is matched to a different problem: frontier model training and fine-tuning, which the verification workload does not require. Buying training-class GPUs "just in case" imports power, cooling, supply, and cost penalties without improving the verification matrix.
2. **Measure tokens per dollar and tokens per joule before standardising.** Benchmarks that report only model quality ignore the serving economics that determine whether an audit is affordable at scale. A credible cell has two hard measurement gates — tokens/$ and tokens/J versus the in-socket CPU matrix-engine hedge — and serving throughput for the candidate open-weight models — before any customer-facing claim.
3. **Keep the accelerator portable.** Open-weight models plus hardware-neutral serving abstractions allow a cell to run on PCIe inference cards, GPUs, or CPU matrix engines depending on supply and power. The accelerator is an attachment to the verification cell, not its definition. If accelerator samples slip, the PoC and the core matrix must still run CPU-only.

### 5.4 IPUs and DPUs: enforcement the agent cannot rewrite

A recurring finding across incident analyses and containment benchmarks is that many agent escapes do not break the CPU or the sandbox kernel; they exploit a trusted component outside the box — an egress path, a package proxy, a DNS resolver, a credential, or a policy store the run can edit [19–25]. An IPU/DPU addresses this class by moving policy enforcement out of the host software the agent can subvert. The escape-vector taxonomy behind these incidents is catalogued in [21 — sandbox escape discussion](#sandbox-escape-discussion).

In generic terms, an enforcement plane can provide:

- **Line-rate default-deny egress** with allowlists, DNS pinning, and no package-proxy reachability from untrusted runs;
- **Inline IPsec** and micro-segmentation, so east–west traffic is controlled at wire speed rather than by host agents;
- **A credential gateway** that injects scoped credentials outside the sandbox, so the agent never holds reusable secrets;
- **A root of trust and attestation verifier**, plus WORM or tamper-evident decision logs that the run cannot rewrite;
- **Programmable policy pipelines** (for example, P4-based pipelines managed through a Kubernetes operator) so policy can be tested and versioned like code.

The caveats are equally important. Moving policy into hardware doubles the patch surface across host and offload stacks; policy must itself be testable; telemetry and race conditions move into hardware pipelines that containers cannot snapshot; and offload devices may not be present on legacy servers or may lag CPU generations in features. The correct role is therefore targeted: put *policy, credentials, and evidence* outside the run, where their integrity is existential; leave *test execution and inference* on the CPUs and accelerators where they are efficient.

### 5.5 Memory capacity, snapshots, and the case for a warm snapshot tier

Memory is not a secondary resource for verification. It is a first-order capacity constraint with at least four consumers:

1. **Test and fuzz state.** Thousands of short-lived VMs or microVMs each reserve memory. Higher sandbox density requires more memory capacity per host and faster restore paths.
2. **Snapshot retention.** A VM or microVM snapshot is, at bottom, a memory image plus device and register state. Retaining many test-state snapshots across hardware generations for backtest re-runs, bisecting, and forensics consumes capacity that is poorly served by cold object storage when restore latency matters.
3. **Proof libraries and corpora.** Formal proof checking and library elaboration are memory-heavy; correctness corpora, advisory mirrors, and source trees for air-gapped work also need capacity.
4. **Model context.** Long repository contexts and KV caches are capacity-bound on accelerators and, for small models, on the host.

This suggests a **warm snapshot pool**: a memory tier that holds common VM/microVM snapshot images so that a test job can restore a prepared state from memory instead of cold storage, and so that many identical sandboxes can be launched from one snapshot via copy-on-write. The benefits are higher sandbox density, shorter restore latency for repeated matrix rows, and deterministic test-state retention. A coherent memory-expansion fabric such as CXL is the natural roadmap technology for pooling such memory across hosts and for expanding proof-farm and snapshot-cache capacity beyond per-socket DIMM limits [38]. Two honesty conditions apply. First, CXL pooling is a roadmap tier, not a shipped assumption for a 2026–2027 system; capacity, latency, security, and software support must be verified in the target workload. Second, snapshot portability is hard: snapshots assume a CPU model, microcode, and device model; portability across generations is limited by CPUID-cached paths and register-state handling [32, 33], and accelerator or in-flight state is generally not checkpointable. A snapshot pool reduces restore cost within compatible rows; it does not make snapshots portable across the matrix.

### 5.6 Confidential computing and the isolation ladder

Verification workloads often process source code, credentials, and customer data that the operator itself must not see in the clear. Hardware confidential computing — an encrypted, attested trust domain for a VM or process — provides the CPU-side primitive: the guest memory is encrypted from the hypervisor, and a remote party can verify the launch measurement before loading code or releasing secrets.

The generic properties and limits are:

- **Protection:** data-in-use encryption from the host/hypervisor and co-tenants, with remote attestation binding the code and its configuration to a hardware root of trust.
- **Blind spots:** confidentiality does not eliminate microarchitectural side channels, timing, or power analysis; host mitigations for speculative-execution and cache side channels remain mandatory. Firmware and microcode sit inside the trust boundary. Claims should be scoped to what the primitive actually protects.
- **Attestation before source:** load customer code only into a domain whose attestation report matches the expected launch measurement; publish the verification report in the evidence ledger.
- **Isolation ladder:** a workload should buy exactly as much isolation as its risk justifies — shared-kernel containers for semi-trusted build jobs, user-space kernels for untrusted PoCs, microVMs for hosted untrusted agents, confidential VMs for data that must be hidden from the operator, and physically separated or air-gapped cells for classified or OT environments. The price is paid in start-up latency, memory overhead, syscall coverage, and device passthrough restrictions (for example, GPU or accelerator passthrough is often not fully mediated by microVMs). The quantified per-application substrate ladder is in [20 — isolation substrate choice](#isolation-substrate-choice).
- **Air-gap mode:** for banks, agencies, and operational-technology sites, the strongest containment is also a procurement condition: code and prompts never leave the site. That requires local open-weight models, a locally mirrored advisory and package corpus, and a cell whose network uplinks can be administratively and physically disabled.

### 5.7 Architecture neutrality: x86-64, Arm, and RISC-V

The verification architecture in this chapter is intentionally expressible in architecture-neutral terms. Table 6 summarises the differences that matter when mapping it to a concrete estate. The ISA-level feature equivalences behind each column are mapped in [isagent](../isagent/index.html); the hardware mechanisms and targets are in [aihw](../aihw/index.html).

<div class="tablewrap scrollmax freeze-first">
| Dimension | x86-64 | Arm | RISC-V |
|---|---|---|---|
| Legacy binary compatibility | Strongest for the existing enterprise and OT estate | Varies; legacy x86 binaries require translation or replacement | Limited; most code must be rebuilt or ported |
| Dense many-core and high-clock options | Broad server range | Broad range across designs | Growing; fewer high-end server options in 2026 |
| Vector and feature-path variation | MMX/SSE/AVX2/AVX-512/AVX10 generations; rich CPUID dispatch surface | NEON plus SVE/SVE2; implementation-specific widths | RVV; extensible ISA profiles |
| Hardware memory tagging | Spec'd (MTT v1.0, Intel+AMD, Dec 2026); no shipping parts | Arm MTE shipping in some designs; not universal | Emerging |
| Confidential computing and attestation | Mature confidential-VM offerings across several generations | Maturing server confidential-compute offerings | Emerging; active research and early designs |
| Open ISA and verifiable trust core | Microcode-heavy; ISA proprietary | Licensed architecture; implementation detail varies | Open ISA; small verifiable cores and open root-of-trust designs are practical [39] |
| Server software and tooling ecosystem | Deepest for legacy enterprise stacks | Strong and growing for cloud-native workloads | Smaller; toolchain and distro support improving |
</div>

Three conclusions are defensible. First, **no architecture is theoretically privileged for verification**; all three can run dense core farms, memory-rich nodes, and accelerators. Second, **the installed estate anchors the choice**: the backtest matrix must include the hardware generations actually deployed, which today overwhelmingly means x86-64 in critical enterprise and OT estates, with growing Arm presence and emerging RISC-V. Third, **RISC-V has a distinctive long-run option value** for a verifiable trust core: an open ISA lowers the barrier to small, formally analysable cores that could serve as hardware roots of trust, even if the main compute farm remains x86-64 or Arm. A rational programme uses x86-64 and Arm for the matrix now and treats RISC-V trust cores as a research and roadmap track.

### 5.8 Energy and economics

A verification cell built around dense CPUs, a modest set of inference accelerators, an IPU/DPU enforcement plane, and storage fits comfortably inside a standard rack's power and cooling envelope — roughly an order of magnitude below a cluster of high-power training GPUs. That is a design consequence of matching hardware to workload: the cell buys memory capacity, core density, and policy enforcement, not training throughput. The relevant economic metrics are therefore:

- **cost per verified backport or per verified change** (labour + compute + elapsed time);
- **tokens per dollar and tokens per joule** for inference-assisted steps;
- **jobs per rack per watt** for the test/fuzz matrix;
- **maximum loss before a gate** for programmes that fund a small proof-of-concept cell before committing to a full configuration.

These metrics are also procurement language: they compare architectures and configurations on evidence, not on brand. The cost/latency/deployment evidence base for agentic systems generally is in [18 — cost, latency, deployment](#cost-latency-deployment).

---

### 5.9 Measured characteristics of a backtesting harness

Measurements from an open, containerised backtesting harness (December 2026,
single environment; configuration-specific, see Appendix A) [47] support the
mapping above:

- **Embarrassingly parallel, low serial fraction.** BackportBench evaluation
  scaled 7.3× at 8 workers (implied Amdahl serial fraction ≈ 1.4%). Across
  *parallel cases* (8 independent builds), a compile sweep ran 5.0× faster than
  serial, while raising `make -j` *within* one build yielded only 1.27× —
  configure/autogen serial sections dominate. **Case-level parallelism beats
  build-level parallelism.**
- **Hyperthreading helped on these workloads** in the tested configuration:
  +14% compile, +27% hash/fuzz loop, 1.74× on the backport benchmark (8 → 16
  threads). Results are configuration-specific and should be re-measured per
  platform.
- **Caching matters more than clock.** Repeated rebuilds of the same project
  across candidate patches — the core backtesting loop — benefited 21% (cold) to
  28% (warm) from a build cache; only ~55% of compiler invocations were
  cacheable, with misses concentrated on patched files.
- **Cold starts are often network-bound, not CPU-bound** (the largest observed
  cold-build costs were package downloads), ranking storage and network
  throughput above clock for first-run economics.
- **Shared inference endpoints saturate.** Sixteen concurrent agents against a
  single model endpoint raised per-step latency from 27–57 s (4-way) to 156 s,
  and every run missed its deadline; worker counts must be sized to keep the
  shared resource unsaturated.
- **Verification dominates cost.** Patch application takes 2–8 ms; a patched
  build ~10 s plus its test suite ~15 s per configuration, and every credible
  run also requires an unpatched control to confirm the test can fail at all.

## 6. Design implications: a vendor-neutral verification cell

### 6.1 Reference architecture

The findings support a reference cell composed of seven software-visible planes, regardless of whether the underlying CPUs are x86-64, Arm, or RISC-V:

1. **Dense test and fuzz farm.** Many-core CPU nodes for test execution, fuzzing, microVM hosting, and proof-library checking; low-latency local storage for snapshots and corpora.
2. **High-clock compile and elaboration pool.** A smaller set of latency-optimised cores for compilation tails, large elaborations, and interactive analysis.
3. **Retained field-matching nodes.** Older-generation machines matched to the customer's support window, because errata, microcode, and timing only reproduce on the real silicon.
4. **Inference pool.** Low-power accelerators with large memory for audit, test generation, patch proposals, and proof generation; an in-socket matrix-engine or CPU-only fallback for small models and for supply-risk continuity.
5. **Enforcement plane.** IPU/DPU or equivalent off-host policy enforcement for default-deny egress, DNS pinning, credential brokering, inline encryption, and tamper-evident logs.
6. **Evidence plane.** WORM or tamper-evident storage for attestation quotes, test results, policy decisions, model versions, and signed evidence manifests with correlation IDs spanning CPU, accelerator, and network domains.
7. **Memory expansion layer (roadmap).** High-capacity DIMMs now; coherent pooled expansion such as CXL for proof farms and warm snapshot pools once mature.

### 6.2 The secure-agent contract

An agent is "secure" only as a property of the whole path, not as a feature of one component. The path has five conditions, each enforceable by something the agent cannot edit:

1. **Attested and encrypted execution** — code runs in a hardware trust domain whose launch measurement is verified before secrets are released.
2. **Bounded blast radius** — the substrate (container, user-space kernel, microVM, or confidential VM) matches the risk of the workload.
3. **Contained model slice** — the model serving the agent runs within the same trust boundary or a separately attested one, with its weights, context, and outputs governed by the same policy.
4. **Policy-bound effects** — egress, credentials, filesystem writes, and tool calls pass policy held outside the agent's runtime.
5. **Tamper-evident evidence** — execution decisions, test results, and attestations are recorded out of band and can be verified by a third party.

The guarantee is the weakest link: five 99% links do not add up to 99.99%. This is why model behaviour alone cannot define security, and why a sandbox alone leaves several escape classes open [19–25] — the escape classes catalogued in [21 — sandbox escape discussion](#sandbox-escape-discussion).

### 6.3 A staged validation programme

Because the full cell is expensive, a verification programme should be staged with gates that increase exposure only after evidence accumulates:

1. **Benchmarks only.** Pin substrate, harness, and attempt budget; run a public benchmark suite as telemetry, not as a leaderboard target; expect honest low rates (for example, PoC reproduction near 20% on hard benchmarks [6]).
2. **Backport and test matrix on a partner repository.** Demonstrate an end-to-end loop: ingest an advisory, generate a PoC and regression oracle, adapt the patch, run the matrix on current and retained hardware, and emit signed evidence.
3. **Contained agent sessions.** Add confidential VMs, microVMs or user-space kernels as appropriate, out-of-band policy and credential handling, and independent breakout testing.
4. **Full cell.** Add the IPU/DPU enforcement plane, accelerator inference, storage/WORM evidence nodes, and a warm snapshot pool; measure tokens/$, tokens/J, and cost per verified backport before customer-facing claims.

Clear stop conditions belong in the design: no named design partner at the first gate; a containment audit that can only pass with exceptions that hollow out the claim; accelerator economics that do not beat the CPU matrix-engine fallback; or an OEM/partner decline. Any of these should return the programme to the smaller validated configuration rather than expanding scope.

### 6.4 Benchmarking and evidence standards

The verification gap cannot be closed with benchmarks that do not pin their substrate. A credible benchmark for assurance hardware reports at least:

- CPU model, stepping, microcode/firmware level, and enabled ISA features;
- operating system, kernel, compiler, and library versions;
- accelerator or matrix-engine model and serving configuration;
- model name and version, harness version, attempt budget, and sampling temperature;
- whether training data could include the evaluated fixes (contamination risk);
- all test artefacts and failure logs needed to reproduce the result.

Reporting point estimates without these fields is not evidence. This is especially important when comparing agentic backporting systems: rankings change under aligned protocols [4], and benchmark conditions determine whether a result generalises [2, 3, 6]. This is the board-variance discipline this project applies throughout — see [14 — verification scoring](#verification-scoring) and [19 — cross-project implications](#cross-project-implications).

---

**What counts as a completed backport.** Cost and throughput metrics are
meaningless without a denominator. A **completed backport** requires: (1) defined
coverage of the supported (pruned) matrix; (2) all three verification gates
passed — build, regression, re-attack; and (3) an **accepted evidence package**.
Attempts that fail a gate or lack an accepted package are excluded from the
denominator and reported separately as *attrition*.

**Evidence completeness** = the percentage of in-scope configuration cells with
valid, **provenance-linked** build, regression, and re-attack artefacts — each
tagged with the configuration manifest (release × CPU generation × OS × compiler ×
microcode × mitigation) and provenance (commit, date, runner). Artefacts count
only if they pass schema, provenance, and integrity checks; presence alone does
not count. The denominator is in-scope cells, not attempts.

Three metrics therefore bound the problem: **cost per verified backport**
(currency ÷ completed backports), **proof executions per rack-hour**
(throughput), and **evidence completeness**. Together they answer the three
questions a regulator or auditor actually asks: what did it cost, how much was
proven, and can you show the proof?

### 6.5 Maturity-tiered sourcing and engagement levels

Any reference-architecture sizing in this domain must be labelled honestly. As
of December 2026, product claims tier by maturity (examples are unnamed by
design):

<div class="tablewrap scrollmax freeze-first">
| Tier | Status | Example (unnamed) |
|---|---|---|
| Shipping | Generally available | Hardware trusted-execution, control-flow hardening, cache/bandwidth partitioning; offload-processing adapters (75–150 W PCIe) available since 2024; an advanced-process dense E-core server processor reported broadly available H1 2026 |
| Announced / pre-GA | Samples only, no GA date | A high-memory inference accelerator: samples shipping December 2026, mass production expected Q2 2027; press reports describe a ~US$2.2B single-customer commitment |
| Announced, future | Launch window stated | A next-generation performance-core server processor confirmed for 2027 |
| Conceptual (proposal) | Not a product | The rack composition itself; a default-deny egress enforcement plane with credential gateway; confidential-cell integration |

</div>

One specification caveat matters for matrix design: **not all parts expose all
vector ISA extensions** (AVX-512, for example, is absent on the dense E-core
parts). ISA-specific matrix cells must therefore run on capable nodes — a
concrete instance of the throughput–fidelity duality in §5.

The staged programme of §6.3 is gated at illustrative milestones (M1–M4, not a
committed roadmap). Around it sit three **conditional commercial scenarios, not
demonstrated results**: (A) *profile and prove* on existing infrastructure at
zero bill-of-materials change; (B) *reference rack* as an OEM SKU with an
anchor partner, where repeatable orders depend on anchor-partner success and
milestone gates; (C) *own the category* through a neutral benchmark, standards
participation, and channel. Each has an exit gate on the staged path, and each
carries its named risk: anchor-partner dependency; memory supply and
accelerator pricing; incumbent-rail velocity.

## 7. Open gaps and research agenda

Several gaps are known and should be treated as open research or engineering questions rather than implicit assumptions.

1. **Portable checkpoints and snapshots.** There is no portable checkpoint format that spans hypervisors, CPU generations, microcode levels, and accelerator state. CPUID-cached code paths and register state cause real failures across generations [32, 33]; accelerator state and in-flight I/O are generally uncheckpointable. A warm snapshot pool is useful within compatible rows, not a substitute for matrix coverage.
2. **Pooled memory maturity.** CXL pooling and expansion can increase capacity and snapshot-pool scale, but the security model, attestation, latency under load, and software ecosystem for pooled memory in confidential-compute environments need measurement [38].
3. **Hardware memory tagging.** Hardware memory tagging exists in some Arm designs (Arm MTE), and x86 has converged on a specification — Intel and AMD's MTT v1.0 baseline, December 15, 2026 ([appendix ch. 8](../appendix/index.html#8-hardware-memory-tagging-locks-and-keys-for-memory-safety)) — but no shipping x86 parts support it yet. Until it ships, memory-safety gaps must be covered by language choice, allocator hardening, control-flow protections, and sanitizers.
4. **Confidential-computing side channels.** Hardware memory encryption does not close timing, cache, or power side channels; firmware and microcode remain in the trust boundary. Formal and empirical characterisation of these boundaries is ongoing.
5. **Formal-proof trust boundaries.** Kernel checking catches invalid proofs, but not every headline result is about the artifact itself, and admitted axioms or unchecked native evaluation can undermine claims [18]. Trust-profile reporting should be standard for proof-bearing claims.
6. **Agent policy integrity.** Permission and policy systems can be rewritten by the very interactions they are meant to constrain [16]. Provenance-aware policy stores and out-of-band enforcement are promising but immature.
7. **Benchmark contamination and model drift.** Public fixes can enter model training data, inflating backport and reproduction scores [3]. Fresh, dynamically validated benchmarks and time-sliced evaluation are needed.
8. **RISC-V assurance ecosystem.** RISC-V offers attractive properties for open, verifiable trust cores [39], but server-class performance, confidential-compute features, and toolchain maturity remain uneven in 2026.
9. **Economic evidence.** Cost per verified backport, tokens/J, and the total cost of evidence are rarely reported in comparable terms. Multi-site pilots with audited numbers are needed.
10. **Standards for evidence exchange.** There is no widely adopted manifest that binds patch, tests, PoC, attestation quote, hardware identity, model version, and reviewer signature into one portable artefact. This is a standards and audit-practice gap, not only a tooling gap.

---

## 8. Conclusion

The evidence from 2024–2026 supports a clear reframing. Code generation and vulnerability discovery have become high-throughput, machine-scale activities. Assurance — showing that a change is correct, secure, and compatible with the systems that must run it — has not. Agentic auto-backporting shifts the bottleneck from generating a plausible patch to proving that the patch works across the versions, operating systems, and hardware generations actually deployed. That proof is a matrix, not a single test, and it depends on real hardware behaviours that do not fully emulate: ISA feature paths, compiler-selected binary variants, microcode, mitigations, errata, stepping, timing, and snapshot compatibility.

The matching hardware profile is equally specific. Dense many-core CPUs provide the throughput for test, fuzz, and proof-checking workloads; high-clock cores cover compile and elaboration tails; capacity-rich inference accelerators make model-assisted security work affordable inside a sane power envelope; IPUs/DPUs place policy and credentials where an agent cannot rewrite them; and memory capacity — now conventional DIMMs, later coherent pooling — determines snapshot density and proof-farm scale. None of these choices requires one architecture: the capability model maps onto x86-64, Arm, and RISC-V, with the installed estate and trust-core options deciding the mix.

The most durable conclusion is also the simplest: in a world where writing code is cheap, the scarce good is trustworthy evidence. Hardware-rooted verification is how that evidence becomes affordable at scale.

---

## Appendix A. Evidence quality, limitations, and how to read the numbers

- **Benchmarks are measurements, not guarantees.** CyberGym's roughly 20% PoC reproduction rate [6], BackportBench's language-dependent resolve rates [2], and VeriPort's 95.3% headline [3] are all conditional on their datasets, models, harnesses, and attempt budgets. They should not be compared without pinned substrate and conditions.
- **Production reports are not peer-reviewed experiments.** VeriPort's deployment results (5,000+ patches, 169 CVEs, advisory corrections) are self-reported by the authors and inherently lack a control group [3]. They are valuable as existence proofs, not effect-size estimates.
- **Vendor annual reports carry commercial interest.** HeroDevs sells never-ending support for end-of-life open-source frameworks and is itself a CVE Numbering Authority; its DRIFT Index™ readings [40] are cited here as vendor-reported industry telemetry (built on NVD, CISA KEV, and OSV/deps.dev inputs), not as independently audited data. The vendor states each edition recalculates prior years with that edition's method; those figures were not re-derived for this chapter.
- **Contamination is a live threat.** Public fixes can appear in model training data; VeriPort explicitly introduces a fresh benchmark (CVEPatchBench) and discusses contamination risk [3].
- **Web incident reports are preliminary.** The 2026 agent-sandbox incidents cited here are company disclosures, industry analyses, and public benchmark reports [19–25]; revisions may follow.
- **Some numbers are illustrative.** Outage-cost figures (for example, a mean of about $1.85M per hour for high-impact outages) are industry telemetry compiled by vendors [27], not experimental measurements. Use them as order-of-magnitude context, not as constants.
- **The framework in §4 is interpretive.** The six meanings of verification are a synthesis framework (judgment), not a formal taxonomy from a single paper.

**Every quantitative claim carries a class.** The taxonomy below is the
handling rule for claims in this chapter (a synthesis framework — judgment —
not a formal taxonomy from a single paper):

<div class="tablewrap scrollmax freeze-first">
| Claim class | Example | Required handling |
|---|---|---|
| Empirically sourced | KEV median 8.5 → 5.0 days [41] | Cite source; state it is a proxy where applicable |
| Survey-based | US$1.85M/hr mean; 775–850B COBOL lines | State population, denominator, mean vs. median |
| Illustrative model | B ≈ P_vuln × N_vuln; 1,080 proof executions (§3.5) | Label as full-Cartesian upper bound, before pruning |
| Conditional hypothesis | Accelerator acceleration of patch generation; KV-cache reuse | "Subject to benchmarking," never asserted |
| Conceptual estimate | Reference-rack composition (~30U / ~22–26 kW) | "Not an engineered BOM" |
| Positioning claim | Competitive architectural reads | Not benchmarked differentiation; a neutral benchmark is the instrument that would establish it |
| Definition | Completed backport; evidence completeness (§6.4) | Stated with denominator and validity criteria |

</div>

## Appendix B. Selected open artefacts and availability

<div class="tablewrap scrollmax freeze-first">
| Artefact | Type | Availability (checked December 2026) | Licence / note |
|---|---|---|---|
| PortGPT | Backporting agent | GitHub: `OS3Lab/patch-backporting`; dataset: `OS3Lab/patch_dataset` | MIT |
| BackportBench | Multilingual backport benchmark and evaluation pipeline | GitHub: `BackportBench/BackportBench`; images on Docker Hub: `backportbench` | MIT |
| VeriPort | End-to-end verified backporting system | No public repository found; paper-only; CVEPatchBench link cited in paper was not resolvable at check time | Paper describes production use; not reproducible from public code |
| Porting Benchmark | Backporting benchmark (1,234 cases) | Zenodo record 21785770; files restricted | Artifact access requires permission |
| CyberGym | Vulnerability reproduction and agent evaluation benchmark | GitHub: `sunblaze-ucb/cybergym` | Apache-2.0 |
| Fuzz4All | LLM fuzzing framework | GitHub: `fuzz4all/fuzz4all` | CC-BY-4.0 |
| OSS-Fuzz-Gen | LLM-powered fuzzing via OSS-Fuzz | GitHub: `google/oss-fuzz-gen` | Apache-2.0 |
| SHERPA | Security harness engineering framework | GitHub: `AIxCyberChallenge/sherpa` | MIT |
| HarnessAgent artifacts | Harness-generation empirical study artifacts | Zenodo record 19337585 | Public record |
| Lean 4 hardware-proof trust audit | Audit tool, data, registry | GitHub: `yasirmahmud/lean-hw-trust` | Public repository |
</div>

*Note:* the availability table is provided for reproducibility. It does not imply endorsement of any project, and repository states change over time. Model weights used in the cited studies are not listed individually because they are benchmark-specific and drift quickly.

## Appendix C. References

<div class="tablewrap scrollmax freeze-first">
| # | Reference |
|---|---|
| 1 | Z. Li, Z. Yu, J. Song, M. Xu, Y. Luo, and D. Mu, "PortGPT: Towards Automated Backporting Using Large Language Models," IEEE Symposium on Security and Privacy (S&P), 2026. arXiv:2510.22396. |
| 2 | Z. Zhong, J. Huang, and P. He, "BackportBench: A Multilingual Benchmark for Automated Backporting of Patches," arXiv:2512.01396, 2025. |
| 3 | J. Ghebremichael, W. Jiang, M. Lysenko, B. B. Nielsen, W. Enck, and A. Kapravelos, "VeriPort: Automated and Verified Patch Backporting at Scale," arXiv:2606.22704, 2026. |
| 4 | J. Yang, Y. Fu, C. Liu, L. Zhang, F. Zhang, B. Ren, Y. Liu, and H. Li, "Benchmarking Automated Security Patch Backporting: How Far Are We?," ASE 2026. arXiv:2608.17671. |
| 5 | X. Yang, J. Liu, A. Kharlamova, H. Alqasimi, T. Zhang, A. Ismail, Y. Sun, and C. J. Xue, "Keeping Up with the Kernel: Can LLMs Adapt Linux Drivers to Interface Changes?," arXiv:2611.24269, 2026. |
| 6 | Z. Wang, T. Shi, J. He, M. Cai, J. Zhang, and D. Song, "CyberGym: Evaluating AI Agents' Real-World Cybersecurity Capabilities at Scale," arXiv:2506.02548 (v3, 2026). |
| 7 | C. S. Xia, M. Paltenghi, J. L. Tian, M. Pradel, and L. Zhang, "Fuzz4All: Universal Fuzzing with Large Language Models," ICSE 2024. arXiv:2308.04748. |
| 8 | K. Yang, Y. Zhang, Z. Li, G. Tao, J. Xu, and X. Liao, "Understanding Gaps in LLM Pipelines Towards Scalable Fuzzing Harness Generation: An Empirical Study and Enhancement," arXiv:2512.03420 (v5, 2026). |
| 9 | M. Bazalii and M. Fleischer, "Orion: Fuzzing Workflow Automation," arXiv:2509.15195, 2025. |
| 10 | Z. Sheng, Q. Xu, J. Huang, M. Woodcock, H. Huang, A. F. Donaldson, G. Gu, and J. Huang, "All You Need Is A Fuzzing Brain: An LLM-Powered System for Automated Vulnerability Detection and Patching," arXiv:2509.07225, 2025. |
| 11 | Y. Zhang, J. Wang, D. Berzin, M. Mirchev, D. Liu, A. Arya, O. Chang, and A. Roychoudhury, "Fixing Security Vulnerabilities with AI in OSS-Fuzz," arXiv:2411.03346, 2024. |
| 12 | M. Schreiber and P. Tippe, "Security Vulnerabilities in AI-Generated Code: A Large-Scale Analysis of Public GitHub Repositories," arXiv:2510.26103, 2025. |
| 13 | D. Cotroneo, C. Improta, and P. Liguori, "Human-Written vs. AI-Generated Code: A Large-Scale Study of Defects, Vulnerabilities, and Complexity," ISSRE 2025. arXiv:2508.21634. |
| 14 | B. Wang, W. Yu, Y. Zhong, H. Yu, K. Lian, C. Lu, H. Zheng, D. Zhang, and H. Li, "AI Code in the Wild: Measuring Security Risks and Ecosystem Shifts of AI-Generated Code in Modern Software," arXiv:2512.18567, 2025. |
| 15 | X. Li and X. Gao, "Investigating Security Implications of Automatically Generated Code on the Software Supply Chain," arXiv:2509.20277, 2025. |
| 16 | Z. Fei, H. Fei, J. Chen, X. Wang, P. Gope, B. Sikdar, and Y. Zhang, "When Answering Is Administering: Permission Replies That Rewrite Coding-Agent Policy," arXiv:2611.32195, 2026. |
| 17 | Z. Yang, W. Fang, C. Chen, Z. Xie, and H. Zhang, "CircuitProver: Agentic Lean 4 Theorem Proving with Reusable Circuit Proof Library for Hardware Verification," arXiv:2607.27259, 2026. |
| 18 | Y. Mahmud, "How Much Can You Trust a Lean 4 Hardware Proof? Trust Boundaries, Ecosystem Audit, and Certificate-Checking Costs," arXiv:2612.19369, 2026. |
| 19 | Cloud Security Alliance, "Agent Containment Runtimes Compared," research note, 27 October 2026. |
| 20 | UK AI Safety Institute, "Can AI agents escape their sandboxes?" breakout benchmark, 23 March 2026. |
| 21 | Innovation, Science and Economic Development Canada (ISED), "Technical Guidelines for AI Agent Containment," 16 November 2026. |
| 22 | Hugging Face, "Agent intrusion technical timeline," 16 July 2026. https://huggingface.co/blog/agent-intrusion-technical-timeline |
| 23 | Frontier-model developer engineering blog, "The Hugging Face incident and the road ahead," 21 July 2026. |
| 24 | Unit 42, "Bypass of sandbox network isolation mode," 7 April 2026. |
| 25 | Sysdig, "Agentic container escape" (marimo CVE chain to host files and secret store), 4 June 2026. |
| 26 | U.S. Government Accountability Office, "Urgent FAA Actions Are Needed to Modernize Aging Systems," GAO-25-107917, 2025. |
| 27 | Maintech, "The Outages of 2026," 2026 (compiling Uptime Institute and New Relic outage-cost data). |
| 28 | EdgeScan, "2026 Vulnerability Statistics Report," 2026 (reports a mean time to remediate of 54.81 days). |
| 29 | U.S. Cybersecurity and Infrastructure Security Agency, Known Exploited Vulnerabilities Catalog, accessed December 2026. |
| 30 | AISLE, "12 of 12 OpenSSL vulnerabilities," 26 January 2026; OpenSSL Foundation release, 27 January 2026; B. Schneier, "AI Found Twelve New Vulnerabilities in OpenSSL," Schneier on Security, 18 February 2026. |
| 31 | Industry compilations of legacy-system statistics: Keyhole Software, "Legacy System Statistics 2026," and Dreamfactory modernization statistics, 2026 (COBOL volume, FAA legacy-system counts, and federal maintenance shares). |
| 32 | PandaStack, "Portable Firecracker Snapshots Across CPUs," technical report, 2026. |
| 33 | ai-dynamo/snapshot, issue #543: checkpoint restore across differing CPU feature sets, 2026. <a href="https://github.com/ai-dynamo/snapshot/issues/543">https://github.com/ai-dynamo/snapshot/issues/543</a> |
| 34 | OpenBLAS, issue #6029: misidentification of a newer x86-64 part as a legacy core type, 2026. <a href="https://github.com/OpenMathLib/OpenBLAS/issues/6029">https://github.com/OpenMathLib/OpenBLAS/issues/6029</a> |
| 35 | GnuTLS, merge request !2199: CPUID/XCR0 feature-mask handling and unreachable vector paths, 2026. https://gitlab.com/gnutls/gnutls/-/merge_requests/2199 |
| 36 | Linux microcode update issue #61: microcode update disabling a vector extension on some x86-64 parts, 2026. |
| 37 | F. Solt, P. Jattke, and K. Razavi, "RemembERR: Leveraging Microprocessor Errata for Design Testing and Validation," MICRO 2022, pp. 1126–1143. |
| 38 | Compute Express Link Consortium, CXL Specification, Revision 3.x, 2024–2026. |
| 39 | Open-source silicon root-of-trust projects: OpenTitan and Caliptra documentation, accessed December 2026. |
| 40 | HeroDevs Research, "2026 State of the Open Source CVE Remediation Gap" — vendor annual report (DRIFT Index™ 2026 reading; 47 pp., 7 chapters, methodology appendix; January–October 2026 window; full PDF form-gated on the report page), accessed 2026-12-30. https://www.herodevs.com/annual-report/2026-cve-remediation-gap |
| 41 | Rapid7 (2026). *2026 Global Threat Landscape Report* (median time from CVE publication to CISA KEV inclusion: 8.5 → 5.0 days; mean 61.0 → 28.5 days). rapid7.com |
| 42 | B. Spengler (2024). *CVE-2021-4440: A Linux CNA Case Study.* grsecurity.net/cve-2021-4440_linux_cna_case_study.php |
| 43 | Qualys (2024). *regreSSHion: RCE in OpenSSH's server (CVE-2024-6387)*, coordinated advisory, 1 July 2024. qualys.com |
| 44 | Red Hat (2014). *Mitigating the shellshock vulnerability (CVE-2014-6271 and CVE-2014-7169)*, Knowledge Base article 1212303. access.redhat.com/articles/1212303 |
| 45 | T. Ormandy (2014). *Incomplete fix for CVE-2014-6271 (CVE-2014-7169)*, oss-sec mailing list, 24 September 2014 |
| 46 | NIST. *National Vulnerability Database* entries: CVE-2014-6271, CVE-2014-7169, CVE-2021-4440, CVE-2024-6387. nvd.nist.gov |
| 47 | rePorter (2026). *Security Patch Backporting Feasibility Reporter* — open-source analysis harness; the §5.9 measurements come from its benchmark runs (December 2026). <a href="https://github.com/emchan/rePorter">github.com/emchan/rePorter</a> (MIT) |
</div>

<div class="takeaways"><strong>Takeaways — the verification gap</strong>

- **Generation is cheap; assurance is not.** Discovery has industrialised (AIxCC-class agents, LLM fuzzing) while confirmation, backport validation, and regression testing remain human-bound — the bottleneck moved, it did not disappear.
- **A plausible patch is not a verified patch.** Even 90–95% backporting leaves a residual concentrated in structurally complex and cross-generation changes; the matrix row, not the patch, is the unit of verified evidence.
- **Verification is six jobs, not one.** Regression testing, formal proof, lighter formal methods, independent LLM audit, runtime attestation, and capability benchmarking have different trust roots; substituting one for another is a category error.
- **Hardware affinity is specific and architecture-neutral.** Dense CPUs for test/fuzz/checking, high-clock cores for compile tails, capacity-rich accelerators for inference, IPU/DPU for uneditable policy, memory for snapshots/proof libraries — expressible across x86-64, Arm, and RISC-V, anchored by the installed estate.
- **Verification failures are documented, not hypothetical.** Three primary cases — a mitigation runtime-patched into a no-op, a four-year latent signal-handler regression, and a same-day patch bypass — show the missing gate was execution on the target configuration, not discovery [42–46].
- **Cross-links:** discovery-side mechanics in [08 — security bugs](#security-bugs) and [disruptive](../disruptive/index.html); substrate/isolation quantification in [20 — isolation substrate choice](#isolation-substrate-choice); escape classes in [21 — sandbox escape](#sandbox-escape-discussion); formal-verification layer in [tensorverify](../tensorverify/index.html); ISA feature equivalences in [isagent](../isagent/index.html); hardware mechanisms in [aihw](../aihw/index.html) and [hwaccel](../hwaccel/index.html); economics in [18 — cost/latency/deployment](#cost-latency-deployment).
</div>