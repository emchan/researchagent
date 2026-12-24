# 20. The market for finding, backporting, and verifying security bugs — and the silicon it demands

Horizon note, 2026-12-23. Three questions: (a) how big is the market for testing/finding security
bugs, backporting the fixes, and testing the backports; (b) does that work require purchasing new
CPUs, old CPUs to retest on, or new CPUs for formal verifiers like Lean 4; (c) what CPU features
actually *close* these bugs. Short answer: the find/fix/verify stack is a ~$20–40B aggregate that is
heavily double-counted across segments; the hardware demand is real but splits three ways (new
silicon for new-feature bug hunting, an old-silicon regression farm for backports, and — contrary to
a common assumption — *no special ISA* for theorem provers, just RAM and cores); and the deepest bug
closing is prevention (memory safety), not detection.

## (a) Market size — with the definition caveat first

The measurement trap: searching "formal verification market size" returns the *identity* verification
(document-check / KYC) industry, ~$14B/yr, which shares five letters and nothing else. Segment figures
also vary widely by scope and overlap (a vulnerability-management platform already contains scanning,
fuzzing, and bounty routing), so the honest presentation is ranges, not a sum:

| Segment | 2025–26 size | Forecast / CAGR | Note |
| --- | --- | --- | --- |
| Vulnerability management | $15.4–19.9B | ~8–11% CAGR to $25B+ by 2030–36 | the anchor category (Qualys, Tenable, Rapid7, Ivanti) |
| Application security (testing) | $10.6–15.9B | 11.5–18.9% CAGR | SAST/DAST/IAST/SCA (Snyk, Checkmarx, Veracode, GitHub) |
| Fuzz testing | $1.2–1.8B | 14.6–18.5% CAGR | tools segment ~62% share (Synopsys Defensics/Mayhem) |
| Bug bounty / crowdsourced security | $0.85–1.62B | 12.8–18.5% CAGR | HackerOne alone paid out $81M in bounties in the last 12 mo (+13% YoY) |
| Coordinated vulnerability disclosure / disclosure platforms | $0.58–1.0B | 12–14.2% CAGR | platform + managed triage + researcher rewards |
| Formal verification tools (software) | $0.43–1.8B | 11.2–14.7% CAGR | small, and the contaminated category; Lean 4/Coq/Isabelle are mostly open source |
| Hardware-assisted verification | $0.79–3.18B | 15.0–15.3% CAGR | emulation/prototype hardware adjacent to formal engines |

- **Backporting and testing the backports is not a cleanly reported market.** It is embedded labor and
  managed services — LTS kernel maintenance (a Linux LTS branch carries ~2 years of backported CVE
  fixes), distro security teams (Debian Security Team, Red Hat Product Security), and vendor PSIRTs.
  It rides inside the vulnerability-management and managed-security numbers rather than appearing as
  its own line. The backport *verification* step (re-testing a fix across supported releases and CPU
  generations) is the hidden cost that the CPU-farm question below is really about.
- **Double-counting caveat:** the $20–40B "aggregate" is not additive — one enterprise dollar often
  sits in vulnerability management, appsec testing, *and* a bounty program simultaneously. The cleanest
  single anchors are vulnerability management ~$15–20B and application security testing ~$10–13B, both
  growing high-single to high-teens.

## (b) New CPUs, old CPUs, or CPUs for formal verifiers?

The three hardware demands are real but distinct, and they are often conflated:

- **New CPUs — yes, for new-feature and new-ISA bug hunting.** You cannot test a bug in, or a mitigation
  for, a feature the silicon does not have: AMX/AVX-512 (dense-matrix and vector bugs), Arm MTE /
  CHERI (memory-tagging and capability semantics), Intel TDX / AMD SEV-SNP / Arm CCA (confidential
  computing — TEE bugs are a growing class), and new speculative-execution surfaces all require the
  silicon that exhibits them. This is a *feature-coverage* purchase: the bug farm must track the
  current microarchitecture to find bugs in it and to validate its mitigations.
- **Old CPUs — yes, for backport regression.** A backport to an LTS kernel or an older release must
  work on the *older* microarchitectures the support window still covers, so the regression farm has to
  retain old silicon (or old microcode/emulation of it). Some bugs are microarchitecture-specific
  (speculative-execution gadgets, cache-hierarchy timing, errata-driven fixes) and reproduce only on
  the affected stepping — so "old ones to retest" is a genuine, ongoing cost, not a one-time purchase.
  This is the hidden hardware line behind the backport-verification labor.
- **Formal verifiers (Lean 4) — no special CPU *features* required.** This is the common misconception.
  Lean 4 / Coq / Isabelle run on commodity x86-64 or ARM64; the bottleneck is **RAM and cores** for
  proof search, elaboration, and kernel checking (large-memory servers, not new ISA). "New CPUs for Lean
  4" is really "more RAM and more cores." The exception is *hardware* formal verification — verifying
  RTL designs with Lean 4 (CircuitProver) or property checkers (JasperGold, VC Formal) — where the
  "CPU" is the *design under verification*, not the host running the prover; the host is still
  commodity. (And the trust caveat from the Lean Proof Trust Profile audit: most headline Lean hardware
  results are kernel-checked but about a Lean *model*, not the artifact — so the prover's host silicon
  is not the trust root.)

## (c) What CPU features actually close these bugs

"Closing" a bug has a hierarchy, and the CPU features matter most at the top (prevention), not the
bottom (detection):

- **Prevent — eliminate the bug class (the deepest close).** Memory-safety features close whole classes
  at the source: Arm **MTE** / **CHERI** catch out-of-bounds and use-after-free (spatial/temporal
  safety) — a hardware runtime check closer to a borrow checker than a sanitizer; control-flow integrity
  (**Intel CET** shadow stack + IBT, **Arm PAC/BTI**) closes control-flow-hijacking classes. Combined
  with memory-safe languages (Rust — see academy ch17), the bug never exists to be found, backported,
  or retested. This is the strongest "close," and it is a silicon + language property, not a service.
- **Mitigate — contain the class when it exists.** Side-channel and isolation features close *exploit*
  paths even when the bug remains: cache partitioning (Intel RDT/CAT), memory encryption (TME/SEV/TDX),
  L1D flush on context switch, and the confidential-computing TEEs (TDX/SEV-SNP/CCA-RME). These do not
  remove the bug; they remove the *attack surface* around it (see academy ch19 for the full feature map).
- **Detect and respond — the largest market, the shallowest close.** Fuzzing, SAST/DAST, bug bounties,
  and the backport-and-verify pipeline are where the $20–40B is spent, but they are downstream of
  prevention: they find and patch bugs that memory safety would have prevented. The market is largest
  here precisely because the class-elimination has not happened.

**The synthesis:** the market is biggest at detection/response (vulnerability management ~$15–20B)
because the industry is still in the detect-and-patch era; the hardware demand is real but splits into
new silicon (feature coverage), an old-silicon regression farm (backport verification), and commodity
RAM/cores (theorem provers — *not* special ISA); and the CPU features that *close* bugs most deeply are
the prevention features (MTE/CHERI/CFI + memory-safe languages), which shrink the very market that
exists to find and backport them. The strategic irony: success at prevention (ch17, ch19) is the
long-run headwind for the detection market — the same dynamic that made memory-unsafe languages a
$10B+ "finding" industry in the first place.

<div class="takeaways"><strong>Takeaways — Ch 20</strong>
<ul>
<li>The find/fix/verify stack is ~$20–40B aggregate but heavily double-counted; anchors: vulnerability management ~$15–20B, appsec testing ~$10–13B, fuzzing ~$1.2–1.8B, bug bounty ~$0.85–1B (HackerOne paid $81M/yr).</li>
<li>Backporting + backport verification is not a reported market — it is embedded LTS/distro labor and managed services; the hidden hardware cost is the old-silicon regression farm.</li>
<li>Hardware demand splits three ways: new CPUs for new-ISA/feature bug hunting (AMX, MTE, CHERI, TEEs), old CPUs for backport regression across the support window, and commodity RAM/cores for Lean 4 — not special ISA.</li>
<li>"New CPUs for formal verifiers" is a misconception: theorem provers are RAM/core-bound, not ISA-bound; hardware formal verification verifies the RTL design, not the host CPU.</li>
<li>CPU features close bugs at three depths: prevent (MTE/CHERI/CFI + memory-safe languages eliminate the class), mitigate (CAT/encryption/TEE contain the exploit path), detect/respond (the largest, shallowest market).</li>
<li>The strategic irony: prevention success (ch17/ch19) is the long-run headwind for the detection market that exists to find and backport bugs.</li>
</ul></div>

- **Sources (orientation):** vulnerability-management / appsec-testing / fuzz-testing / bug-bounty
  market reports (The Business Research Company, Mordor Intelligence, Future Market Insights,
  Dataintelo, Marketintelo, TrendX, Compare Market Research, Emergen Research, GMI) — 2025–26 base
  years, 8–18% CAGRs; HackerOne 9th Annual Hacker Powered Security Report ($81M bounties, +13% YoY);
  formal-verification tooling landscape (Coq/Rocq, Lean 4, Isabelle/HOL, TLA+, CBMC, Z3/CVC5; JasperGold
  / VC Formal / Questa for RTL); CircuitProver (agentic Lean 4 hardware verification, arXiv 2607.27259);
  Lean Proof Trust Profile audit (borowiecki 2612.19369: 86.6% kernel-checked, model-vs-artifact gap);
  the identity-verification contamination caveat (AI Tech Equity formal-verification note). Cross-links:
  academy ch17 (Rust vs C/C++ bug finding — prevention), ch19 (CPU features for containers/Rust —
  MTE/CHERI/CFI/TME), ch18 (roles of the CPU); hwaccel docs containerization-open-problems; disruptive
  source 19 (trusted foundry / secure packaging). **Cluster note:** this source is the market-sizing +
  silicon-demand complement to the disruptive AI-bug-finding cluster — sources 07 (AI finding bugs /
  security), 08 (security of AI code), 09 (formal verification of AI code), 11 (security AI bug-discovery
  era), 20 (AI verifying traditional software + found-bug scale), 21 (AI designs hardware / autonomous
  bug finding), 22 (AI co-designs hardware+software) — which carry the technical/process treatment; this
  source sizes the market (part a) and the CPU-purchase demand (part b).