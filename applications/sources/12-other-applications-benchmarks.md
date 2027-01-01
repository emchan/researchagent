# Other applications + benchmarks
Beyond the seven owned domains, the 2026 evaluation landscape includes the benchmarks cross-referenced above (SWE-bench Verified boards, support-domain metrics, medical suites, RTL clusters, deep-research suites, security suites). Two structural observations apply repository-wide: **benchmark infrastructure is itself a market** (Harbor Hub, Vals AI, llmbenchmark.ai, benchleader, theaggregate.ai all publish boards with different harnesses/normalizations), and **contamination is now a first-class concern** (rolling task sets in Terminal-Bench 4.1, unseen-configuration protocols in AgentKernelArena, synthetic-task training in QUEST).

Other / Table 12 — benchmark family map (this report's coverage)

<div class="tablewrap scrollmax freeze-first">
| Family | Members cited here | Ownership |
|---|---|---|
| Terminal/task completion | Terminal-Bench 2.x/4.1, TB-Science | this project; infrastructure in agentic-ecosystem |
| Tool–agent–user | τ-bench, τ²-bench (retail/airline/telecom/banking/KR) | this project |
| Kernel optimization | AgentKernelArena | this project; kernels in hwaccel; proofs in tensorverify |
| Repo-level coding | SWE-bench Verified (boards), mini-swe-agent harness | this project; horizon in disruptive |
| Security | SEC-bench, CVE-Bench, CyberGym, CyberExplorer, SecTest-Eval | this project |
| Medical | PhysicianBench, TeleMedBench, MedScribe, MedConv/ACI-BENCH | this project |
| RTL/hardware | VerilogEval v2, RTLLM 2.0, CVDP, ChipBench, RTL-BenchLS, LeanHardware | this project; hardware in aihw |
| Deep research | BrowseComp, DeepResearch Bench, GAIA, WideSearch, DeepSearchQA, QUEST, AREX | this project; trends in disruptive |
</div>
<div class="takeaways"><strong>Takeaways — other</strong>

- Boards disagree by design (harness, normalization, attempt budget); cite board + harness + date with every score.
- Contamination controls (rolling sets, unseen configurations, synthetic training) are the current frontier of benchmark design.
- Each family maps to a canonical sibling project — link, don't duplicate.
</div>
