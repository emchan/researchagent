# AI designs hardware: autonomous chip design, AI aiding human designers, and AI finding bugs in silicon

**Problem statement.** "AI designs hardware" is three distinct capabilities that are easy to
conflate, and the honest framing separates them by *who holds the loop*. (a) **Autonomous design**
— the AI closes the design loop itself (floorplan, RTL, verification, signoff), with the human
setting intent and approving the tapeout; the production evidence is placement (AlphaChip) and
bounded-agentic RTL/verification (OpenAI×AMD, Cadence Level-5). (b) **AI aiding human designers**
— the AI is a copilot/assistant (ChipNeMo, EDA copilots) that predicts, explains, generates scripts,
and converts informal intent into formal specs, while the human drives. (c) **AI finding bugs in
hardware** — the AI localizes, root-causes, and fixes functional defects in RTL/verilog (LocFree,
AssertSolver, SAiGE, BugGen), the hardware analogue of the software bug-finding era in chapters
07/20. The 2024-2026 shift is real but *uneven*: demonstrations advertise L3-L4 autonomy while
production sits at L1-L2, and the same model capability that finds hardware bugs also *generates*
them (RTLReviewBench's false-rejection asymmetry). Discovery is not the bottleneck — *verified,
signoff-clean, tapeout-able* design is.

## How it works (mechanism, quantified)

**Autonomous design — placement is the solved sub-problem, and the contested one.** Google's
AlphaChip posed chip floorplanning as a reinforcement-learning problem with an edge-based graph
convolutional network; it generates floorplans "superior or comparable to humans in all key metrics
(power, performance, area) in under six hours," and is the first deep-RL method used in production to
design hardware products (macro placements frozen and taped out in TPU-v5) `[1][2]`. Deployment grew
generation over generation: TPU v5e = 10 AlphaChip-placed blocks / 3.2% average wirelength reduction
vs the human physical-design team; 6th-gen Trillium = 25 blocks / 6.2% reduction; it also placed
blocks in Google's Axion Arm datacenter CPU `[2][3]`. Google open-sourced the algorithm (2022,
`google-research/circuit_training`) and a pre-trained checkpoint (Aug 2024) so external designers can
pre-train on TPU blocks and transfer `[3]`. **But the claim is actively contested:** a CACM
meta-analysis (Madden & Markov) finds Google RL *lags* human designers, simulated annealing, and
commercial tools on wirelength — RePlAce is 30-35% better, and the Google approach averaged 1.35×
RePlAce's wirelength (NTUplace 1.01-1.04, feng-shui 1.13, annealing 1.17) — and on *time-to-place*
Circuit Training took 32.31 h vs 12.5 h for annealing vs 0.05 h for a commercial Cadence tool; the
authors allege the Nature paper's integrity is "substantially undermined" by errors in conduct,
analysis, and reporting, and Moshe Vardi calls the assertions "hype of research" `[4][5]`. The
sober reading: AI placement is a real, shipping optimization, but the "superhuman" framing outran the
public benchmarks.

**Autonomous design — the agentic-EDA autonomy ladder.** Industry (Synopsys, Cadence) and academia
agree on an L0-L5 ladder by analogy to autonomous driving `[12][13]`: L0 no automation; L1
AI-assisted (point-tool ML: placement, timing prediction, parameter tuning); L2 AI-augmented
(bounded multi-step subtasks, code generation + fixing); L3 AI-supervised (agent manages a complex
flow, human reviews checkpoints); L4 end-state autonomy (spec→tapeout with self-planning/verification);
L5 full autonomy within a defined scope. The academic survey frames the 2018-2023 era as *L2 copilots
that predict* (congestion prediction, Bayesian optimization) and the current frontier as *L3 agentic
orchestration* — agents with "hands" (tool-use) and "eyes" (log reading) that decompose tasks,
generate RTL/Tcl, and close loops on syntax/hold violations `[12]`. The enabler is the shift from
pixel GUIs to code-based orchestration (Tcl/Python), treating EDA tools as executable environments
`[12]`.

**Autonomous design — the 2026 vendor claims (and the bounded reality).** Cadence announced the
ChipStack AI Super Agent at Computex 2026 as the "first fully autonomous virtual engineer," claiming
up to 10× productivity for design/testbench coding, test-plan creation, regression orchestration, and
debug/auto-fix, with validation cycles "weeks → less than a day" `[7]`; Cadence's own Rob Knoth
tempered this to "bounded Level 5 in one domain," with the bulk of super-agent tech at "advanced
Level 4" `[8]`. Synopsys announced AgentEngineer (Sep 28, 2026): seven domain-specific long-horizon
agents (coverage closure, PPA closure, analog design, mask synthesis, FEA/CFD/EM coding) plus an eighth
open lane for customer-built agents `[9]`. Siemens launched the Fuse EDA AI Agent (Mar 16, 2026), a
multi-agent orchestrator across its portfolio (Catapult C++→RTL, Questa One verification, Aprisa
place-and-route/timing/power, Solido, Veloce, Tessent DFT), built on NVIDIA Agent Toolkit + Nemotron
models `[11]`. The most concrete *silicon* evidence is OpenAI×AMD: using GPT-o3 mini since early 2025,
OpenAI reported up to **14% PPA improvement over heavily optimized baselines on AMD's flagship GPU IP**
by rewriting SystemVerilog RTL — "roughly a year of progress achieved in less than 5 months" — with
AMD verifying single-digit-percentage PPA gains on its next-gen flagship CPU and shipping some rewrites
to manufacturing `[6]`. OpenAI and Synopsys signed a multi-year, revenue-shared partnership (Sep 30,
2026) to build GPT-Synopsys, a model trained to *operate EDA tools as an expert engineer would* `[10]`.

**AI aiding human designers — the copilot tier that actually ships.** NVIDIA built ChipNeMo (and Bug
NeMo) as internal LLMs trained on proprietary architecture documentation covering *every GPU NVIDIA
has ever developed*; they act as engineering assistants that explain complex hardware blocks to junior
designers, so "NVIDIA no longer has to bother senior engineers with things that can be done by LLMs"
`[15]`. Tom's Hardware's framing of the same shift: AI is "starting to out-design chip engineers in
*narrow* areas," with the biggest wins at the *low end of the flow* — converting informal
natural-language specifications into formal descriptions a tool can act on — and "there is still a lot
of human guidance" (Igor Markov) `[8][15]`. Synopsys.ai ships five commercial copilots/advisors with
reported 2-5× design productivity (Knowledge Assistant: up to 70% faster time-to-answer; Workflow
Assistant: up to 60% faster time-to-solution, 20× on specific cases) `[9]`. The human-in-the-loop
tier is where autonomy is *bounded and auditable*: an agentic hardware design/verification study
reported >95% coverage and 97.73% final assertion pass rate, with strategic HITL intervention averaging
27 min/design `[25]`.

**AI finding bugs in hardware — the RTL bug-finding wave.** This is the hardware analogue of chapter
07's software bug-finding, and it is now measurable. *Localization:* LocFree (LLM hierarchical
reasoning) localizes 76.8% / 82.5% / 87.3% of bugs within Top-1 / Top-3 / Top-5 ranks across 26
Verilog designs containing 397 bugs `[16]`. *Assertion repair:* AssertSolver (open-source, synthetic
training data + learning from error responses) hits 88.54% bug-fixing pass@1, beating o1-preview by up
to 11.97% (DAC 2025) `[17]`. *Agentic verification:* PRO-V-R1 (first trainable open-source agentic RTL
verification framework, DAC 2026) reaches 57.7% functional correctness and 34.0% robust fault
detection vs 25.7% / 21.8% for the base model `[18]`. *Production bug closure:* an LLM-assisted
3-phase/4-stage methodology (RAG-guided functional-property extraction + sub-expression breakdown)
corrected ≈60% of functional bugs across 5 OpenTitan IP cores `[19]`. *Closed-loop on real silicon
RTL:* SAiGE localized, root-caused, and fixed **15 distinct functional correctness bugs across 7 RTL
modules** of a production RISC-V vector processor (PULP Ara), each with an atomic upstream-cherry-pickable
commit and a Spike-vs-Ara differential reproducer validated against the golden ISA model; the final
18-reproducer regression passed 18/18 at 2/4/8/16 lanes `[20]`. *Bug synthesis for verification:*
BugGen (self-correcting multi-agent pipeline) produced 500 unique realistic RTL bugs at 94% functional
accuracy, 17.7 validated bugs/hour (>5× manual expert insertion), and surfaced **104 previously
undetected bugs** in OpenTitan regressions `[21]`.

**The asymmetry that bounds all of it.** RTLReviewBench (12 commercial + open-weight models) finds a
consistent asymmetry: LLM hardware reviewers *rarely accept buggy code but often reject correct code*,
producing **more than five false rejections for every missed bug** — and synthetic mutants *hide* part
of the problem (models miss far fewer injected bugs than real ones) `[22]`. The First Silicon benchmark
(86 real hardware-bug fixes from open-source chip designs, 84 genuine, adjudicated by a formal
checker) is the sobering counterweight: the best configuration (Claude Fable 5.2, extra-high effort)
catches **20.9% (18/86) cleanly with zero false alarms**, two of every three alarms are false, and
**54 of the 84 genuine fixes are caught cleanly by none of the five configurations**; on the 3 bugs
fixed after the models' training cutoff, the catch rate is **0/3** `[23]`. A verification-guided
multi-agent framework (VGMA) shows the same over-claiming: on 261 *injected* defects it places the
faulty line first for 47.9% (75.1% top-5) and repairs 73.3% within 25 queries, but on *real* GPT-3.5/4
generations end-to-end functional repair reaches only **5.6%** — "mutation corpora substantially
overstate what line-local repair achieves on real LLM defects" `[24]`.

## Current state of the art (2024-2026)

- **Placement: shipping but contested.** AlphaChip is in production across TPU generations and Axion,
  open-sourced with a transfer checkpoint; the "superhuman" claim is contradicted by independent
  meta-analysis (lags annealing/commercial tools on wirelength and time) `[1][2][3][4][5]`.
- **Autonomy ladder consensus.** L0-L5 (industry) / L0-L4 (academic) numbering converged in 2025-2026;
  the honest production position is L1-L2 with *bounded* L3-L4 demonstrations `[8][12][13]`.
- **2026 agentic-EDA arms race.** Cadence ChipStack (Level-5 claim, bounded to one domain), Synopsys
  AgentEngineer (7+1 agents) + GPT-Synopsys, Siemens Fuse (NVIDIA Nemotron/Agent Toolkit) — all pitch
  "autonomous engineer," all tempered by vendor admissions of bounded autonomy `[7][8][9][10][11]`.
- **First credible silicon-level PPA numbers.** OpenAI×AMD's 14% PPA gain on a flagship GPU IP
  (verified by AMD, partly shipped to manufacturing) is the strongest public evidence that frontier
  models improve *real* RTL, not just benchmarks `[6]`.
- **Hardware bug-finding is real but low-precision.** Localization (LocFree Top-1 76.8%) and assertion
  repair (AssertSolver 88.54% pass@1) are strong on *their* benchmarks; on real, held-out hardware bugs
  the clean-catch rate is ~20% with ~2/3 false alarms, and post-cutoff bugs are caught 0% `[16][17][22][23]`.
- **Workforce framing.** Meta's MTIA grew from 125 mm² to 5.5× reticle size (10× design complexity)
  with *constant headcount* — the "more chips, same people" (Jevons) reading; the UCSD "Cognitive
  Silicon Design" workshop catalogues five structural barriers (evaluation standards, training data,
  opaque failures, workforce readiness, trust) in the capability-vs-deployment gap `[14]`.

## Key players / vendors

- **Autonomous placement:** Google DeepMind / Google Brain (AlphaChip; Nature 2021; circuit_training
  open-source) `[1][2][3]`.
- **Frontier-model RTL design:** OpenAI (GPT-o3 mini → AMD flagship GPU/CPU; GPT-Synopsys partnership)
  `[6][10]`; AMD (verified 14% PPA, shipped rewrites) `[6]`.
- **EDA agentic platforms:** Cadence (ChipStack AI Super Agent, Level-5 claim; NVIDIA-powered) `[7][8]`;
  Synopsys (AgentEngineer, Synopsys.ai copilots, GPT-Synopsys) `[9][10]`; Siemens (Fuse EDA AI Agent,
  Questa One Agentic Toolkit; NVIDIA Nemotron/Agent Toolkit) `[11]`.
- **Internal design copilots:** NVIDIA (ChipNeMo, Bug NeMo — trained on all-NVIDIA-GPU architecture docs)
  `[15]`.
- **Hardware bug-finding research:** LocFree (IEEE 2026) `[16]`; AssertSolver (SEU-ACAL, DAC 2025)
  `[17]`; PRO-V-R1 (DAC 2026) `[18]`; TODAES LLM-assisted Verilog bug closure `[19]`; SAiGE
  (Fermions, production RISC-V) `[20]`; BugGen (arXiv 2025) `[21]`; RTLReviewBench (arXiv 2026)
  `[22]`; First Silicon / Umwelt (benchmark) `[23]`; VGMA (TCSISR 2026) `[24]`.
- **Skeptics / auditors:** Igor Markov (ICCAD/academic; CACM meta-analysis with Madden), Moshe Vardi
  (Rice) — the "unfounded skepticism" critics of AI-for-chip-design hype `[4][5][8]`.

## Quantified numbers (each tied to a citation)

| Quantity | Value | Source |
|---|---|---|
| AlphaChip floorplan generation time | < 6 hours (vs weeks/months human) | [1] Nature 2021 |
| AlphaChip TPU v5e → Trillium blocks placed | 10 → 25 blocks | [2] DeepMind blog |
| AlphaChip wirelength reduction (v5e → Trillium) | 3.2% → 6.2% vs human team | [2] DeepMind blog |
| Independent meta-analysis: RePlAce vs Google RL wirelength | RePlAce 30-35% better; Google avg 1.35× | [4] CACM 3676845 |
| Time-to-place: Circuit Training vs annealing vs Cadence | 32.31 h vs 12.5 h vs 0.05 h | [4] CACM 3676845 |
| OpenAI×AMD PPA gain on flagship GPU IP | up to 14% vs heavily optimized baseline | [6] OpenAI |
| OpenAI×AMD progress framing | ~1 year of progress in < 5 months | [6] OpenAI |
| Cadence ChipStack productivity claim | up to 10×; validation weeks → <1 day | [7] Cadence PR |
| Cadence autonomy admission (Rob Knoth) | "bounded Level 5 in one domain"; bulk at "advanced Level 4" | [8] Tom's Hardware |
| Synopsys AgentEngineer agent count | 7 domain agents + 1 open customer lane | [9] Futurum |
| Synopsys.ai copilot productivity | 2-5×; Knowledge Assistant 70% faster; Workflow 60% (20× specific) | [9] Synopsys blog |
| LocFree RTL bug localization (Top-1/3/5) | 76.8% / 82.5% / 87.3% (26 designs, 397 bugs) | [16] IEEE 11534301 |
| AssertSolver bug-fixing pass@1 | 88.54% (+11.97% over o1-preview) | [17] DAC 2025 |
| PRO-V-R1 functional correctness / fault detection | 57.7% / 34.0% (vs base 25.7% / 21.8%) | [18] DAC 2026 |
| TODAES LLM Verilog bug correction rate | ≈60% across 5 OpenTitan IP cores | [19] TODAES 3733237 |
| SAiGE production RTL bugs fixed | 15 bugs / 7 modules; 18/18 reproducer regression | [20] Fermions |
| BugGen synthetic RTL bugs | 500 unique @ 94% accuracy; 17.7/hr; 104 new OpenTitan bugs | [21] arXiv 2506.10501 |
| RTLReviewBench false-rejection asymmetry | >5 false rejections per missed bug | [22] arXiv 2611.21678 |
| First Silicon clean-catch (best config) | 20.9% (18/86); 54/84 caught by none; 0/3 post-cutoff | [23] Umwelt |
| VGMA repair: injected vs real LLM defects | 73.3% (injected) vs 5.6% (real) end-to-end | [24] TCSISR |
| Meta MTIA complexity growth, constant headcount | 125 mm² → 5.5× reticle (10×) | [14] UCSD workshop |
| Agentic HITL intervention cost | ~27 min/design; 97.73% final assertion pass | [25] arXiv 2507.02660 |

## Cross-links to sibling subprojects

- [07 ai-finding-bugs-security](#deepdive-07-ai-finding-bugs-security) — the *software* bug-finding
  era (LLM fuzzing, vuln discovery, APR); this chapter is the *hardware/RTL* analogue (LocFree,
  AssertSolver, SAiGE, BugGen) and adds the false-rejection asymmetry that software chapters lack.
- [20 ai-verifying-traditional-software](#deepdive-20-ai-verifying-traditional-software-and-found-bug-scale)
  — AI verifying human-written software; the same "discovery ≠ remediation" economics, and the same
  "value shifts to evidence/fix throughput" conclusion, here applied to signoff-clean silicon.
- [10 workload-hardware-co-evolution](#deepdive-10-workload-hardware-co-evolution) — AI-designed
  hardware closes the co-design loop (models influence the chips that train them; Meta MTIA's 10×
  complexity at constant headcount is the workforce expression).
- [15 future-cpu-design-space](#deepdive-15-future-cpu-design-space) — the design-space context this
  chapter's autonomy ladder operates in.
- [19 trusted-foundry-secure-packaging](#deepdive-19-trusted-foundry-secure-packaging) — if AI writes
  the RTL, the *creation* trust boundary (foundry, CAD tools, model provenance) becomes the security
  question; an AI-generated design from an untrusted model/foundry can carry inserted Trojans.
- hwaccel [hw-dependent-bugs](../hwaccel/index.html#hw-dependent-bugs) — software bugs that only
  manifest on certain silicon; AI finding *those* is the runtime-side counterpart of finding RTL bugs.
- hwaccel [training-collapse](../hwaccel/index.html#training-collapse) — hardware reasons a run dies;
  AI-designed hardware adds a new failure class (model-generated RTL defects, RTLReviewBench's rejected-correct-RTL).
- aihw topic 27 (README) — the trust stack for AI-assisted design; same "value shifts to evidence"
  economics: certification/triage/fix throughput become the product.
- [academy](../academy/index.html) — foundation chapters on what RTL/verification/signoff are.
- [applications](../applications/index.html) — Terminal-Bench / verification scoring context for AI-found bugs.
- [22 ai-codesigns-hardware-and-software](#deepdive-22-ai-codesigns-hardware-and-software) — the closed
  co-design loop this chapter's AI-designed hardware participates in; AI-as-designer (this chapter) is one
  input to the AI-closed measure→diagnose→edit→verify loop (ch 22).

## Guardrail lens (topics 12/10)

- **Bounded autonomy is the safety property.** The shipping pattern is not "AI designs chips alone" but
  "AI closes loops under human-set intent and approved signoff" (Cadence's own "bounded Level 5 in one
  domain"; OpenAI×AMD human-verified rewrites; HITL 27 min/design). Guardrails = where the human holds
  the irreversible decision (tapeout, signoff approval).
- **The generator-finder loop is self-referential.** The same model class generates RTL *and* finds its
  bugs; RTLReviewBench's >5:1 false-rejection-per-missed-bug and First Silicon's 0/3 post-cutoff catch
  show that AI bug-finding does *not* cleanly bound AI bug-generation — independent formal checkers
  (the Spike golden model, simulation-confirmed labels) are the durable guardrail, not peer models.
- **Hype asymmetry is a guardrail failure mode.** "Superhuman layouts" / "Level 5" claims outran public
  benchmarks (CACM meta-analysis; Vardi's "hype of research"); the guardrail is demand-for-public
  benchmarks and independent replication before production trust.

## Honest gap list

- **No public tapeout of a *fully* AI-designed chip.** The strongest silicon evidence (OpenAI×AMD 14%
  PPA) is block-level RTL improvement verified by AMD, not an end-to-end AI-to-tapeout; the "Level 5"
  claims are vendor-defined and bounded.
- **AlphaChip's "superhuman" claim is unresolved.** Independent meta-analysis contradicts it on
  wirelength/time; Google has not released the proprietary TPU blocks or public benchmarks to settle it.
- **Hardware bug-finding benchmarks are small and adversarially kind.** First Silicon's 86 fixes and
  RTLReviewBench's simulation-confirmed labels are the only held-out real-bug evidence, and both show
  low clean-catch + high false-alarm; injected-defect corpora (VGMA, BugGen) overstate real-world repair.
- **Post-cutoff / novel-architecture bugs are uncaught.** First Silicon's 0/3 on bugs fixed after the
  training cutoff is a clean demonstration that memorization ≠ bug-finding capability.
- **Trust/provenance of AI-generated RTL is unaddressed in the public record.** If model-generated RTL
  is taped out, the foundry/CAD-tool/model supply chain (chapter 19) inherits a new insertion surface;
  no vendor publishes provenance attestation for AI-authored blocks.

## Takeaways

- "AI designs hardware" is three loops, not one: autonomous (AI closes it, human approves), assisted
  (human drives, AI predicts/generates), and bug-finding (AI localizes/fixes RTL). Conflating them
  overstates autonomy.
- The only *uncontested* autonomous win is placement (AlphaChip), and even that is contested by
  independent meta-analysis; the ladder's honest production rung is L1-L2 with bounded L3-L4 demos.
- The strongest real-silicon evidence is OpenAI×AMD's AMD-verified 14% PPA gain on a flagship GPU IP —
  block-level, human-verified, partly shipped — not a vendor's "Level 5" autonomy claim.
- AI finding hardware bugs is real but low-precision on held-out data (~20% clean-catch, ~2/3 false
  alarms, 0/3 post-cutoff), and the generator-finder loop is self-referential: peer models do not bound
  each other; formal checkers and golden ISA models do.
- The durable value shifts to *evidence and fix throughput* — independent verification, provenance, and
  signoff — exactly the conclusion chapters 07/20 reach for software; silicon just raises the stakes
  because the artifact is permanent and unpatchable post-fabrication (chapter 19).

## References

| # | Source | URL | Type |
|---|---|---|---|
| 2 | How AlphaChip transformed computer chip design (Google DeepMind) | https://deepmind.google/blog/how-alphachip-transformed-computer-chip-design | vendor blog |
| 3 | Jeff Dean: AlphaChip naming, TPU generations, Axion, open-source checkpoint | https://x.com/jeffdean | vendor post |
| 5 | That Chip Has Sailed: A Critique of Unfounded Skepticism Around AI for Chip Design | https://arxiv.org/abs/2411.10053 | preprint |
| 6 | Advancing chip design with OpenAI models (Jalapeño; AMD partnership) | https://openai.com/index/advancing-chip-design-with-our-models | vendor blog |
| 7 | Cadence Unleashes ChipStack AI Super Agent (Level-5 claim) | https://www.cadence.com/en_US/home/company/newsroom/press-releases/pr/2026/cadence-unleashes-chipstack-ai-super-agent-pioneering-a-new.html | vendor PR |
| 8 | The state of agentic AI in chip design tools in 2026 (Tom's Hardware; Knoth "bounded Level 5") | https://www.tomshardware.com/tech-industry/semiconductors/the-state-of-agentic-ai-in-chip-design-tools-in-2026-cadence-synopsys-and-siemens-all-pitch-autonomous-engineers | press |
| 9 | Synopsys AgentEngineer / Synopsys.ai copilots (Futurum + Synopsys blog) | https://futurumgroup.com/insights/synopsys-autopilot-aims-to-consolidate-chip-design-around-one-stack/ | analyst |
| 10 | OpenAI and Synopsys Announce GPT-Synopsys (Sep 30, 2026) | https://news.synopsys.com/2026-09-30-OpenAI-and-Synopsys-Announce-GPT-Synopsys-Frontier-Intelligence-to-Revolutionize-Chip-Design | vendor PR |
| 11 | Siemens launches Fuse EDA AI Agent (Mar 16, 2026) | https://news.siemens.com/en-us/siemens-fuse-eda-ai-agent | vendor PR |
| 12 | The Dawn of Agentic EDA: A Survey of Autonomous Digital Chip Design | https://arxiv.org/abs/2512.23189 | preprint |
| 13 | Agentic Chip Design: A Survey of Architectures, Design Methodologies, and Evaluation | https://www.alphaxiv.org/abs/2610.agentic-chip-design-survey.pdf | preprint |
| 14 | Toward Cognitive Silicon Design: Structural Barriers and an Industry Roadmap (UCSD NEWS26) | https://vlsicad.ucsd.edu/NEWS26/TowardsCognitiveSiliconDesign-04032026_Workshop_Final.pdf | workshop |
| 15 | Silicon Volley: Designers Tap Generative AI for a Chip Assist (NVIDIA ChipNeMo/Bug NeMo) | https://blogs.nvidia.com/blog/llm-semiconductors-chip-nemo | vendor blog |
| 20 | SAiGE: Closed-Loop Agentic Bug-Fixing on a Production RISC-V Vector Processor (Fermions 2026) | https://fermions.co/papers/saige-riscv-bugfixing.pdf | industry paper |
| 21 | BugGen: A Self-Correcting Multi-Agent LLM Pipeline for Realistic RTL Bug Synthesis | https://arxiv.org/abs/2506.10501 | preprint |
| 22 | RTLReviewBench: LLM Hardware Reviewers Rarely Miss Bugs but Routinely Reject Correct RTL | https://arxiv.org/abs/2611.21678 | preprint |
| 23 | First Silicon: a benchmark of real hardware bugs for AI models (Umwelt 2026) | https://umwelt.vision/first-silicon | benchmark |
| 24 | A Verification-Guided Multi-Agent Framework for Reliable RTL Generation and Optimization (VGMA) | https://tcsisr.org/index.php/ojs/article/download/98/97/185 | journal |
| 25 | Hey AI, Generate Me a Hardware Code! Agentic AI-based Hardware Design & Verification | https://arxiv.org/abs/2507.02660 | preprint |

### Paywalled

*Full text requires a subscription or payment; kept here for provenance (moved 2027-01-01).*

| # | Source | URL | Type |
|---|---|---|---|
| 1 | A graph placement methodology for fast chip design (Nature 2021) | https://www.nature.com/articles/s41586-021-03544-w | journal |
| 4 | Reevaluating Google's RL for IC Macro Placement (CACM, Madden & Markov) | https://dl.acm.org/doi/full/10.1145/3676845 | journal |
| 16 | LocFree: LLM-based RTL bug localization via hierarchical reasoning (IEEE 2026) | http://ieeexplore.ieee.org/document/11534301 | journal |
| 17 | Rights and Wrongs: An LLM for Solving Assertion Failures in RTL Design (AssertSolver, DAC 2025) | https://dl.acm.org/doi/10.1109/DAC63849.2025.11133324 | conference |
| 18 | PRO-V-R1: Reasoning Enhanced Programming Agent for RTL Verification (DAC 2026) | https://dl.acm.org/doi/10.1145/3770743.3803912 | conference |
| 19 | LLM-assisted Bug Identification and Correction for Verilog HDL (TODAES 2025) | https://dl.acm.org/doi/10.1145/3733237 | journal |

