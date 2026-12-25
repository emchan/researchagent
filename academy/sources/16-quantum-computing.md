# 16. Quantum computing: different rules, different-shaped problems

**Gist.** Quantum computers change the rules of computation: superposition and entanglement give
algorithmic speedups only for problem shapes with hidden structure (period-finding → Shor breaks
RSA/ECC; amplitude amplification → Grover gives a quadratic search gain; simulation of quantum
systems stays native). Everything else (most ML, most business analytics) has no known quantum
advantage. The practical deadline is cryptographic, not computational: migration clocks (NIST IR
8547: vulnerable schemes deprecated after 2030, disallowed after 2035; high-impact federal systems
2030/2031) and harvest-now-decrypt-later set the timeline for crypto-agility, not qubit counts.

**Where the detail lives.** Full chapter — qubit intuition, error correction milestones (2026:
Quantinuum 99.9995% logical fidelity; IBM/UChicago 70 logical qubits; Google magic-state
cultivation), resource estimates for RSA-2048, and the migration clocks:
[appendix — quantum computing](../appendix/index.html#16-quantum-computing-different-rules-different-shaped-problems).
Adjacent homes: `disruptive` (quantum-vs-crypto wave), `academy` basics chapters for the classical
substrate.
