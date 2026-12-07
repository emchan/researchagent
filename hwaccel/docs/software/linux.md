# Findings — linux

Generated from [`findings.db`](../../findings.db) — 1 findings across 1 backend. See also [`findings.md`](../findings.md) (all projects) and [`index.html`](../../index.html) (interactive).

## Summary table

| Backend | Findings | Latest commit (date) | Example |
|---|---:|---|---|
| `ai` | 1 | `292ac9b693fa` (2026-12-06) | Linux 7.4-rc6 |
| **all** | **1** | | |

## Findings

### 1. Linux 7.4-rc6

- **Commit:** `292ac9b693fa0ccb541abb54c60a8507507ce364`
- **Author / Date:** Linus Torvalds (2026-12-06)
- **File:** `.clang-format`
- **Backend:** `ai`
- **Notes:** Adds Compute Acceleration Framework (DRM_ACCEL) integrating AMD AI Engine, Intel NPU, Arm Ethos-U, Qualcomm Cloud AI, Rocket NPUs and Habana Labs AI accelerators into the DRM/GPU subsystem, exposing acceleration devices via accel/ accel* device nodes and IOCTL interfaces for userspace submission of ML/DL workloads.

