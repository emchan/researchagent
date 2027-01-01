# 7. Quantum computing: different rules, different-shaped problems

## The one-sentence idea

A quantum computer does not try-to-be-fast at everything: it computes with physical
systems that obey quantum rules — **superposition**, **entanglement**, and
**interference** — and for a few specific problem shapes (simulating nature, breaking
certain cryptography, searching structured spaces) those rules offer shortcuts no
classical machine can match, while for ordinary data-crunching (including today's AI) it
offers nothing.

## Bits vs qubits: the spinning-coin picture

A classical **bit** is a coin lying flat: heads (0) or tails (1). A **qubit** is the same
coin photographed mid-spin: a blend of heads-and-tails possibilities with precise
*amplitudes* (numbers saying how much of each). Two extra ingredients make the blend
useful rather than merely uncertain:

- **Interference:** amplitudes can cancel or reinforce, like waves in a pond. A quantum
  algorithm choreographs cancellations so wrong answers erase themselves and right answers
  amplify — noise-cancelling headphones, applied to computation.
- **Entanglement:** qubits can be linked so their blends are correlated in ways no
  classical description captures — measure one and the other's outcome is constrained
  instantly. Entanglement is the wiring that lets interference act across many qubits at
  once.

Measurement ends the spin: you get one classical answer, sampled with probabilities set by
the amplitudes. Quantum algorithms are therefore best thought of as *probability-shaping
machines*: arrange interference so the answer you need is the likely measurement outcome.

## Why quantum machines are so hard to build

![Qubit intuition and the post-quantum crypto deadline](../assets/fig-quantum-basics.svg)

Those spinning coins despise the world: heat, vibration, and stray electromagnetic noise
jostle them (**decoherence**), and operations themselves err. Today's devices run
hundreds-to-thousands of error-prone **physical qubits**; useful computation needs
**logical qubits** — one reliable qubit encoded across many physical ones, continuously
checked and repaired by **quantum error correction**. The threshold theorem says this
works *if* physical error rates are low enough: below threshold, adding more physical
qubits suppresses logical errors exponentially. Google's Willow chip (105 superconducting
qubits) demonstrated below-threshold surface-code scaling in 2024 (published in *Nature*, 2025):
doubling code distance more than halved the logical error rate `[verified]`. The remaining
gap to practical fault-tolerant machines is large but now has a demonstrated engineering
path; most players target it for the late 2020s `[reported]` (company roadmaps below).

## The algorithms that matter, in plain words

- **Simulating nature (Feynman's original motivation, 1982):** molecules and materials
  *are* quantum systems, so a quantum computer simulates them natively — catalyst and
  battery design, drug-relevant molecules, materials science. This is the most credible
  near-term application class.
- **Shor's algorithm (factoring/searching periodicity):** exponential speedup for factoring
  large integers and discrete logarithms — the mathematics under RSA and elliptic-curve
  cryptography. Needs a large fault-tolerant machine; irrelevant to symmetric ciphers
  beyond a square-root speedup (Grover, below).
- **Grover's search:** quadratic speedup for unstructured search ("try all possibilities"
  problems) — real but modest, and hostage to error-correction overheads.
- **Optimization and sampling:** annealing and heuristic quantum methods are marketed for
  logistics/finance scheduling; evidence of durable advantage over the best classical
  heuristics remains contested `[reported]`.

## Relation to AI: complements, not replacements

- **No near-term [LLM](../llm/index.html) speedup:** language models are giant classical matmuls (Chapters 3–6);
  quantum devices do not accelerate them, and loading classical data into qubits
  ("QRAM") is not expected to be practical. Anyone claiming quantum LLMs soon is selling
  something.
- **Quantum machine learning (QML)** is a research niche — quantum kernels, variational
  circuits trained with classical optimizers — plagued by data-loading costs and
  "barren plateaus" (gradients vanishing in huge landscapes) `[secondary]`.
  Expect classical AI to keep winning general ML.
- **Synergy runs the other way:** *classical* AI already helps quantum hardware —
  neural-network decoders run in real time on Willow's error correction, and ML drives
  calibration and control. GPU–QPU hybrid near-term workflows (e.g. quantum-gate
  simulation on GPUs) are the realistic near-term pairing.
- **Quantum-generated data for AI:** if quantum machines simulate molecules/materials
  classically infeasible, the resulting datasets feed classical ML (property prediction,
  generative models) — a plausible medium-term pipeline, not a shortcut around training.

## Relation to crypto: the concrete deadline

Shor-capable fault-tolerant machines would break RSA and elliptic-curve key exchange.
Because adversaries can **harvest now, decrypt later** (record encrypted traffic today,
decrypt when the machine exists), migration is already underway: NIST finalized
post-quantum standards in 2024 (ML-KEM key encapsulation, ML-DSA signatures), and
governments/vendors publish migration timelines through the early 2030s `[verified]`.
Symmetric crypto (AES) is only halved in effective strength by Grover — larger keys
suffice. Quantum key distribution and quantum networks are a separate, narrower technology
(physics-guaranteed key agreement over dedicated links), not a general internet upgrade.

## Who the big players are, and what they do `[reported]`

No modality has won; each trades speed, fidelity, and scale differently. Roadmaps are
company targets, not promises.

| Player | Modality | What they do / flagship |
|---|---|---|
| IBM Quantum | Superconducting | Largest cloud quantum fleet (Heron-class processors); public roadmap to fault-tolerant "Starling" (~2029 target) and Qiskit software stack |
| Google Quantum AI | Superconducting | Willow chip: below-threshold error correction (2024, *Nature* 2025); "Quantum Echoes" verifiable-advantage claim (2025) |
| Quantinuum | Trapped ion | Highest gate fidelities; H2 and Helios (98-qubit barium-ion) systems, Apollo fault-tolerant target |
| IonQ | Trapped ion | Commercial Forte/Tempo systems on AWS/Azure/GCP clouds; Oxford Ionics electronic qubit control acquisition |
| Atom Computing | Neutral atom | 1,200+ atom tweezer arrays; "Magne" error-corrected system with Microsoft (~50 logical qubits target) |
| PsiQuantum | Photonic | Silicon-photonics chips from GlobalFoundries wafers; million-qubit fault-tolerant ambition, no full machine yet |
| Microsoft | Topological (claimed) | Majorana-based processors (Azure Quantum); topological-qubit claims remain scientifically contested |
| D-Wave | Quantum annealing | Commercial annealers since 2011; optimization sampling, different model from gate-based machines |
| Rigetti, IQM, QuEra, Pasqal, Infleqtion | Superconducting / neutral atom | Cloud-accessible research systems; neutral-atom platforms emphasize large atom counts and analog simulation |
| USTC / Chinese programs | Superconducting + photonic | Zuchongzhi processors and Jiuzhang photonic sampling systems; state-scale research programs |

## Potential applications, honestly ranked

Credible first: quantum simulation for chemistry/materials; sensing and metrology
(quantum sensors are nearer-term than quantum computers); specialized optimization where
structure suits the hardware. Speculative: broad optimization/finance advantage,
quantum-enhanced ML. The recurring lesson of the field: classical algorithms keep getting
better too, so every quantum-advantage claim must be re-checked against them.

**Check yourself**

1. Why does a quantum computer need error correction even though classical bits are
   checked by redundancy already?
2. Why is post-quantum migration urgent *now* if fault-tolerant machines are years away?
   (Two words: harvest now.)
3. A startup promises a quantum LLM in 2027. Using Chapters 3–5 plus this chapter, list
   two independent reasons for skepticism.

**Go deeper in researchagent:** [`disruptive`](../disruptive/index.html) tracks quantum
claims with evidence labels; [`hwaccel`](../hwaccel/index.html) documents GPU simulation of
quantum circuits; [`tensorverify`](../tensorverify/index.html) covers verification, the
field quantum software most conspicuously lacks.

<div class="takeaways"><strong>Takeaways — Ch 16</strong>
<ul>
<li>Qubits use superposition, interference, and entanglement; algorithms shape measurement probabilities toward desired answers.</li>
<li>Noise and decoherence require quantum error correction to build reliable logical qubits from physical ones.</li>
<li>Most credible quantum advantages fit specific shapes such as simulating nature, Shor factoring, or Grover search.</li>
<li>Quantum devices offer no near-term LLM speedup, while classical AI increasingly helps quantum hardware itself.</li>
<li>Shor-capable machines would threaten RSA and elliptic-curve cryptography, making post-quantum migration urgent now.</li>
</ul></div>
