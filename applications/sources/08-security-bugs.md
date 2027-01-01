# Finding security bugs
Defensive, remediation-oriented only: explicitly authorized code, sandboxed/isolated testing, least privilege, responsible disclosure, human review. The evidence base in 2026 includes **SEC-bench** (arXiv 2605.26548; multi-agent scaffold auto-constructing repositories with real vulnerabilities; NeurIPS version exists), **CVE-Bench** (Zhu et al. 2025, cited 157; sandbox for exploiting real web-app CVEs), **CyberGym/ExploitGym**, **CyberExplorer** (arXiv 2602.08023), and **SecTest-Eval** (PoC generation for 203 vulnerable C/C++ functions). An ICLR 2026 paper reports an agent pipeline that identified and confirmed **34 zero-day vulnerabilities**, all responsibly disclosed <span class="tag tag-reported">reported</span> (proceedings.iclr.cc).

Vendor reference tooling: Anthropic's [defending-code-reference-harness](https://github.com/anthropics/defending-code-reference-harness) (autonomous recon→find→verify→report→patch for C/C++ memory vulnerabilities; the repo says it is unmaintained, a reference not a product) with its find-and-fix guide (threat model → sandbox → discovery → independent verification → triage → patching), [oss-scanner](https://github.com/anthropics/oss-scanner) (enrolled-repository scanning in isolated VMs; findings are not human-reviewed), and OpenAI's [codex-security](https://github.com/openai/codex-security) (CLI + SDK + GitHub Action; standard/deep scans; SARIF/JSON/CSV output). The accompanying guide's key insight: **detection scales while verification, triage, patching, and final remediation remain the bottleneck**.

Security bugs / Table 9 — evidence classes that must stay separate

<div class="tablewrap scrollmax freeze-first">
| Claim | Established by | NOT established by |
|---|---|---|
| "suspicious code exists" | static analysis, LLM review, fuzzing triage | — |
| "the bug is reachable" | reachability analysis, PoC in authorized sandbox | pattern matching alone |
| "the bug reproduces safely" | sandboxed reproduction, sanitizers | static claims |
| "the patch is correct" | regression tests + reattack + variant checks | a passing benchmark |
| "no other bugs remain" | formal verification / exhaustive testing (rare) | any of the above |
</div>
Metrics that matter: true/false positive and negative rates, precision/recall, severity+exploitability accuracy, reachable-vulnerability recall, reproduction rate, duplicate rate, unique real bugs, patch correctness, human triage burden, and responsible-disclosure compliance. Never invent CVEs, exploits, patches, vulnerability counts, or affected versions.

<div class="takeaways"><strong>Takeaways — security bugs</strong>

- Agent pipelines now confirm real zero-days at disclosure scale (34 in one ICLR 2026 paper) — but detection is not remediation.
- Five evidence classes (suspicious → reachable → reproducible → patched → absence) must never be collapsed into one score.
- Reference harnesses are references, not products: unmaintained status, no human review of findings, authorized-testing-only.
</div>
