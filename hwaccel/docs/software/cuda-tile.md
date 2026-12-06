# Findings — cuda-tile

Generated from [`findings.db`](../../findings.db) — 9 findings across 1 backend. See also [`findings.md`](../findings.md) (all projects) and [`findings.html`](../findings.html) (interactive).

## Summary table

| Backend | Findings | Latest commit (date) | Example |
|---|---:|---|---|
| `cuda` | 9 | `25732e3308ab` (2026-11-06) | [Release] CUDA Tile IR 13.5.0 |
| **all** | **9** | | |

## Findings

### 1. [Release] CUDA Tile IR 13.1 - Initial open-source release

- **Commit:** `0a78d51e5c57196011120d9d38797fbbc6e7d22a`
- **Author / Date:** Diego Caballero (2025-12-17)
- **File:** `test/Dialect/CudaTile/ops.mlir`
- **Backend:** `cuda`
- **Notes:** Initial open-source release of CUDA Tile IR 13.1, NVIDIA's tile-level intermediate representation/dialect (built on LLVM/MLIR) for writing GPU kernels without CUDA SIMT code.

### 2. [Release] CUDA Tile IR 13.1.6

- **Commit:** `9d5be8a17a69f2fba2d46a38b8bc635add57af9c`
- **Author / Date:** Brunno Goldstein (2026-02-23)
- **File:** `lib/Dialect/CudaTile/IR/CudaTile.cpp`
- **Backend:** `cuda`
- **Notes:** CUDA Tile IR 13.1.6 release — dialect ops, verifier and Python bindings for tile-level GPU programming.

### 3. [Release] CUDA Tile IR 13.2.0

- **Commit:** `0859212ad19f71133a9b940c05323286cbf28a05`
- **Author / Date:** Diego Caballero (2026-03-04)
- **File:** `test/Dialect/CudaTile/ops.mlir`
- **Backend:** `cuda`
- **Notes:** CUDA Tile IR 13.2.0 release.

### 4. [Release] CUDA Tile IR 13.3.0

- **Commit:** `2e5ccba66fb3afdba34b26cf358418283027c248`
- **Author / Date:** Diego Caballero (2026-05-27)
- **File:** `test/Dialect/CudaTile/ops.mlir`
- **Backend:** `cuda`
- **Notes:** CUDA Tile IR 13.3.0 release.

### 5. [Release] CUDA Tile IR 13.4.0

- **Commit:** `7e8e2e68fa219716103824c01f7303367cf7df8d`
- **Author / Date:** Diego Caballero (2026-09-10)
- **File:** `test/Dialect/CudaTile/ops.mlir`
- **Backend:** `cuda`
- **Notes:** CUDA Tile IR 13.4.0 release.

### 6. [Release] CUDA Tile IR 13.5.0

- **Commit:** `25732e3308abd43c0aa9007a7b3b012598bbcf15`
- **Author / Date:** Diego Caballero (2026-11-06)
- **File:** `test/Dialect/CudaTile/ops.mlir`
- **Backend:** `cuda`
- **Notes:** CUDA Tile IR 13.5.0 release, the current CUDA-toolkit-aligned version of the tile dialect.

### 7. Remove Nvidia proprietary license

- **Commit:** `802d9378800a3b7c9f88875206e84b2746d6991b`
- **Author / Date:** Diego Caballero (2025-12-20)
- **File:** `cmake/IncludeCompilerChecks.cmake`
- **Backend:** `cuda`
- **Notes:** Replaces the NVIDIA proprietary license header, unblocking redistribution of the tile IR sources.

### 8. [LLVM-FIX] Breaking commit d6a4b2ad0b90 - 2026-11-03

- **Commit:** `0192668c0315a21013846641dfaa369aa53ed8a3`
- **Author / Date:** Diego Caballero (2026-11-03)
- **File:** `cmake/IncludeLLVM.cmake`
- **Backend:** `cuda`
- **Notes:** Keeps the tile dialect building against upstream LLVM after a breaking LLVM change (d6a4b2ad0b90) — the project tracks LLVM as an external project.

### 9. [LLVM-FIX] Breaking commit 34eb59dd4bb2 - 2026-02-11

- **Commit:** `2d2039a8d84d9a068cfdd143e8af35965721f704`
- **Author / Date:** Diego Caballero (2026-02-11)
- **File:** `lib/Bytecode/Reader/BytecodeReader.cpp`
- **Backend:** `cuda`
- **Notes:** Another upstream-LLVM breaking-commit compatibility fix, showing the dialect's dependence on LLVM/MLIR core APIs.

