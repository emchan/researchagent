# World models & physical AI: generative world models, VLA policies, sim-to-real

**Problem statement.** "Physical AI" is the claim that the next capability step is agents that act in the *real* world (robots, driving, embodied control), and that the bottleneck is no longer perception or language but *dynamics*: predicting what happens next given an action. Two research programs attack this. (a) *Generative world models* learn a simulator of the environment — video-latent or token-based — that can be rolled forward under actions (GAIA-1/2 for driving, Cosmos for physical AI, Genie for interactive worlds, V-JEPA 2 for predictive video). (b) *Vision-Language-Action (VLA) policies* map observations+instructions directly to actions by reusing internet-scale VLM pretraining (RT-2, OpenVLA, π0, GR00T). The two are complementary: world models generate the training signal / digital twin; VLA policies are the deployed controller. The hardware consequence — which of these is compute-bound vs memory-bound, and where the real-time constraint bites — is the co-design surface this chapter tracks.

## How it works (mechanism, quantified)

**Learned-model planning is the root.** MuZero showed an agent can plan (Atari, Go, chess, shogi) with a *learned* dynamics model instead of a perfect simulator, matching or beating value-only methods by planning through an implicit model (arXiv:1911.08265). DreamerV3 generalized this: a single world-model algorithm (RSSM latent + actor-critic) that masters diverse domains without per-domain tuning (arXiv:2301.04104). DayDreamer pushed world-model RL onto *physical* robots, learning inside the world model to sample-efficiently acquire real-world skills (arXiv:2206.14176). The mechanism common to all: learn `p(next latent | current latent, action)`, then plan/control through it — the same predict-then-act loop that defines a world model.

**Generative world models as simulators.** GAIA-1 introduced a generative world model for autonomous driving that predicts future video conditioned on the vehicle's actions (arXiv:2309.17080); GAIA-2 extended this to a latent-diffusion, multi-view, multi-agent controllable world model addressing fine-grained control and camera consistency (arXiv:2503.20523). UniSim framed the goal as learning interactive real-world simulators from data (arXiv:2310.06114). Genie is the scale landmark: an 11B-parameter foundation world model trained unsupervised from unlabelled internet video, with a spatiotemporal video tokenizer enabling action-controllable virtual worlds from text/image/sketch prompts (arXiv:2402.15391). NVIDIA's Cosmos positions a *world foundation model platform* for physical AI — a digital twin of the world that developers fine-tune into customized world models (arXiv:2501.03575). V-JEPA 2 combines internet-scale video with a small amount of robot interaction data to get understanding, prediction, and planning from a self-supervised joint-embedding predictive architecture (arXiv:2506.09985).

**VLA policies: web knowledge → robot control.** RT-2 showed a VLM trained on internet-scale data can be co-trained end-to-end for robot control, gaining semantic generalization from web pretraining (arXiv:2307.15818). OpenVLA open-sourced this recipe (arXiv:2406.09246); π0 added a flow-matching action expert for dexterous generalist control (arXiv:2410.24164); GR00T N1 targets generalist *humanoid* robots with a foundation model over diverse data (arXiv:2503.14734). The VLA line is where the "world model" becomes a deployed policy rather than a simulator.

**Sim-to-real is still the grounding constraint.** Domain randomization remains the baseline bridge: train on randomized simulated renders so the real world "appears as just another simulation" (arXiv:1703.06907). Every world-model/VLA claim ultimately has to survive contact with real hardware; the sim-to-real gap is why physical-AI demos lag benchmark demos.

## Current state of the art (2024-2026)

- **World models crossed the foundation-model threshold.** Genie (11B, unsupervised from internet video) and Cosmos (a *platform* for world foundation models) mark the shift from per-task dynamics models to general, fine-tunable world models (arXiv:2402.15391, 2501.03575).
- **Driving world models went multi-view/multi-agent.** GAIA-2's latent-diffusion world model unifies multi-agent interaction, fine-grained control, and multi-camera consistency — the domain-specific requirements GAIA-1 did not address (arXiv:2503.20523).
- **VLA became a recognized model class.** RT-2 → OpenVLA → π0 → GR00T N1 is a clear 2023-2025 lineage, with π0's flow-matching action expert and GR00T's humanoid focus as the 2025 frontier (arXiv:2307.15818, 2406.09246, 2410.24164, 2503.14734).
- **Predictive video is converging with world models.** V-JEPA 2's self-supervised video → predict → plan loop is the same object as a world model, reached from the representation-learning side (arXiv:2506.09985).
- **Physical-AI is now a vendor platform category.** NVIDIA Cosmos explicitly packages "train digitally first" (digital twin of policy + world) as a platform (arXiv:2501.03575) — the clearest signal that world models are being productized, not just studied.

## Key players / vendors

- **Wayve:** GAIA-1/GAIA-2 driving world models (arXiv:2309.17080, 2503.20523).
- **NVIDIA:** Cosmos world-foundation-model platform for physical AI (arXiv:2501.03575); Jetson/Thor embodied deployment targets.
- **DeepMind:** Genie (arXiv:2402.15391); MuZero lineage (arXiv:1911.08265).
- **Meta:** V-JEPA 2 (arXiv:2506.09985).
- **Google/Stanford/Berkeley robotics:** RT-2 (arXiv:2307.15818), OpenVLA (arXiv:2406.09246), π0 (arXiv:2410.24164).
- **NVIDIA GR00T:** GR00T N1 humanoid foundation model (arXiv:2503.14734).
- **Hafner et al. (Dreamer line):** DreamerV3 (arXiv:2301.04104), DayDreamer (arXiv:2206.14176).

## Quantified numbers (each tied to a citation)

| Quantity | Value | Source |
|---|---|---|
| Genie scale | 11B parameters; foundation world model; unsupervised from unlabelled internet video | arXiv:2402.15391 |
| DreamerV3 scope | single algorithm mastering diverse domains without per-domain tuning | arXiv:2301.04104 |
| MuZero | planning with a learned model matches/beats value-only on Atari/Go/chess/shogi | arXiv:1911.08265 |
| GAIA-2 | latent-diffusion world model; multi-view + multi-agent + fine-grained control | arXiv:2503.20523 |
| V-JEPA 2 | internet-scale video + small interaction data → understand/predict/plan | arXiv:2506.09985 |
| Cosmos positioning | world foundation model platform; "train digitally first" digital twin | arXiv:2501.03575 |
| Domain randomization | randomized sim renders bridge the reality gap | arXiv:1703.06907 |

## Cross-links to sibling subprojects

- [academy](../academy/index.html) — foundation chapters (what a policy/model is) underlying world-model/VLA concepts.
- [hwaccel](../hwaccel/index.html) — per-backend kernel coverage: which accelerators run world-model rollout / VLA inference.
- [isagent](../isagent/index.html) — ISA-level view of the matmul/attention kernels world models depend on.
- [tensorverify](../tensorverify/index.html) — correctness guardrail for world-model/VLA numerics.
- [aihw](../aihw/index.html) — AI-hardware context: real-time control constraints vs batch throughput.
- [llm](../llm/index.html) — model-side context: VLA as an extension of the LLM/VLM stack.
- [applications](../applications/index.html) — deployment patterns (driving, humanoid, embodied) where world models decide feasibility.
- [agentic-ecosystem](../agentic-ecosystem/index.html) — embodied agents as an agentic workload.
- [evolution](../evolution/index.html) — the grounding layer: what must be true at each stack level for each disruptive path (world models is one of the tracked paths).

## Guardrails + co-evolution lens (topics 12/10)

World models are a guardrail-relevant transformation in an unusual way: the *model is the safety case*. A driving world model (GAIA-2) or a physical-AI digital twin (Cosmos) is used to generate and evaluate the very behaviors a robot/driving policy must satisfy, so an incorrect world model is a source of confidently wrong physical action — the guardrail is equivalence/coverage checking between the world model and reality (sim-to-real, domain randomization as the bridge, arXiv:1703.06907). Co-evolution: world-model rollout is memory-bandwidth- and latency-bound in a way batch LLM inference is not; the real-time constraint of embodied control is exactly the hardware-side pressure that shapes accelerator design (deterministic latency vs throughput), the workload-hardware co-design loop applied to physical AI.

## Honest gap list

- **End-to-end sim-to-real success rates** for world-model-trained policies are vendor/demo-reported and not standardized; gap recorded.
- **Real-time latency budgets** for embodied control (how many ms a world-model rollout may take) are not publicly quantified per platform; gap recorded.
- **World-model fidelity metrics** (how good is a generated rollout vs reality) lack a shared benchmark across GAIA/Cosmos/Genie; gap recorded.
- **VLA generalization beyond the training embodiments** is thinly documented; gap recorded.

## Takeaways

- "Physical AI" splits into two complementary programs: generative world models (learned simulators) and VLA policies (deployed controllers); both reduce to predict-then-act.
- World models crossed the foundation-model threshold in 2024-2026 (Genie 11B, Cosmos platform); driving world models went multi-view/multi-agent (GAIA-2).
- VLA is a recognized model class with a clear lineage (RT-2 → OpenVLA → π0 → GR00T N1).
- The grounding constraint is still sim-to-real; domain randomization remains the baseline bridge.
- For embodied/real-time workloads the binding constraint is deterministic latency, not batch throughput — that is the hardware co-design pressure this topic exposes.

## References

| # | Reference | Type | What it supports |
|---|---|---|---|
| 1 | GAIA-1: A Generative World Model for Autonomous Driving (Hu et al., Wayve, 2023) — https://arxiv.org/abs/2309.17080 | arXiv | Generative world model for driving |
| 2 | GAIA-2: A Controllable Multi-View Generative World Model for Autonomous Driving (Russell et al., 2025) — https://arxiv.org/abs/2503.20523 | arXiv | Latent-diffusion multi-view/multi-agent world model |
| 3 | V-JEPA 2: Self-Supervised Video Models Enable Understanding, Prediction and Planning (2025) — https://arxiv.org/abs/2506.09985 | arXiv | Predictive video → plan |
| 4 | Cosmos World Foundation Model Platform for Physical AI (NVIDIA, 2025) — https://arxiv.org/abs/2501.03575 | arXiv | World foundation model platform; digital twin |
| 5 | DreamerV3: Mastering Diverse Domains through World Models (Hafner et al., 2023) — https://arxiv.org/abs/2301.04104 | arXiv | General world-model RL |
| 6 | UniSim: Learning Interactive Real-World Simulators (2023) — https://arxiv.org/abs/2310.06114 | arXiv | Real-world simulator learning |
| 7 | Genie: Generative Interactive Environments (Bruce et al., DeepMind, 2024) — https://arxiv.org/abs/2402.15391 | arXiv | 11B foundation world model from video |
| 8 | MuZero: Mastering Atari, Go, Chess and Shogi by Planning with a Learned Model (Schrittwieser et al., 2019) — https://arxiv.org/abs/1911.08265 | arXiv | Planning with learned model |
| 9 | RT-2: Vision-Language-Action Models Transfer Web Knowledge to Robotic Control (2023) — https://arxiv.org/abs/2307.15818 | arXiv | VLA web-knowledge transfer |
| 10 | OpenVLA: An Open-Source Vision-Language-Action Model (2024) — https://arxiv.org/abs/2406.09246 | arXiv | Open VLA recipe |
| 11 | π0: A Vision-Language-Action Flow Model for General Robot Control (2024) — https://arxiv.org/abs/2410.24164 | arXiv | Flow-matching action expert |
| 12 | GR00T N1: An Open Foundation Model for Generalist Humanoid Robots (NVIDIA, 2025) — https://arxiv.org/abs/2503.14734 | arXiv | Humanoid foundation model |
| 13 | DayDreamer: World Models for Physical Robot Learning (2022) — https://arxiv.org/abs/2206.14176 | arXiv | World-model RL on physical robots |
| 14 | Domain Randomization for Transferring Deep Neural Networks from Simulation to the Real World (Tobin et al., 2017) — https://arxiv.org/abs/1703.06907 | arXiv | Sim-to-real bridge |
