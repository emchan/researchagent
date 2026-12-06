# Findings — megakernels

Generated from [`findings.db`](../../findings.db) — 4 findings across 1 backend. See also [`findings.md`](../findings.md) (all projects) and [`findings.html`](../findings.html) (interactive).

## Summary table

| Backend | Findings | Latest commit (date) | Example |
|---|---:|---|---|
| `cuda` | 4 | `d94e12c8fcb0` (2025-05-28) | allowing gpu target to be set with env var |
| **all** | **4** | | |

## Findings

### 1. initial commit

- **Commit:** `f1983a87325f3175989e7b118d9d7d7918c0a19a`
- **Author / Date:** Jordan Juravsky (2025-05-27)
- **File:** `include/noop.cuh`
- **Backend:** `cuda`
- **Notes:** Initial commit: a whole-model Llama inference megakernel built on ThunderKittens. Implements a persistent on-device kernel with controller/consumer/loader/storer roles and instruction queues (dispatch.py), so the entire transformer forward pass runs as one kernel launch and avoids CUDA launch/sync overhead entirely.

### 2. allowing gpu target to be set with env var

- **Commit:** `d94e12c8fcb009bd66b7eb5dddf15bef56c144d3`
- **Author / Date:** Jordan Juravsky (2025-05-28)
- **File:** `demos/low-latency-llama/Makefile`
- **Backend:** `cuda`
- **Notes:** Allows the GPU target (compute capability) to be set via an environment variable instead of a hard-coded architecture flag, so the megakernel can be built for different GPU generations.

### 3. llama repl, generator bugfixes

- **Commit:** `7726693251ed9f18a56130be532b6c4032192d94`
- **Author / Date:** Jordan Juravsky (2025-05-28)
- **File:** `megakernels/generators.py`
- **Backend:** `cuda`
- **Notes:** Fixes bugs in the llama REPL and the token generator inside the megakernel harness (correctness fixes for the fused decoding loop).

### 4. diff testing improvements

- **Commit:** `ff372b158df616f04a3234da985a84233c0f0ea6`
- **Author / Date:** Jordan Juravsky (2025-05-28)
- **File:** `megakernels/instructions.py`
- **Backend:** `cuda`
- **Notes:** Improves the differential testing harness that compares megakernel output against reference PyTorch execution, the project's main kernel-correctness check.

