# GGML Vulkan Flash Attention: Lowering to Modeled Vulkan Instructions

## Overview

This document explains how GGML's Vulkan flash attention implementation is lowered into the modeled SPIR-V instructions in TensorLean, and the formal proofs that establish the correspondence.

## 1. Flash Attention Algorithm

The flash attention algorithm computes attention scores and applies them to values, using a two-pass approach:

1. **Forward pass**: For each query block, compute Q·K^T, apply softmax, then V·P^T
2. **Rescaling**: Maintain running max and sum for numerical stability

The key operations are:
- Matrix multiplication (Q·K^T and V·P^T)
- Exponential function (softmax)
- Maximum reduction (running max)
- Sum reduction (running sum)

## 2. Vulkan Code Structure

The main Vulkan file is `flash_attn.comp`, which includes:
- `flash_attn_base.glsl`: Core attention logic
- `dot_product_funcs.glsl`: Dot product implementations
- `flash_attn_dequant.glsl`: Dequantization functions
- `types.glsl`: Type definitions

### Key Components

```glsl
// Dot product using fused multiply-add
ACC_TYPE dot_product(FLOAT_TYPEV4 a, FLOAT_TYPEV4 b, ACC_TYPE acc) {
    return fma(ACC_TYPE(a.x), ACC_TYPE(b.x), fma(ACC_TYPE(a.y), ACC_TYPE(b.y),
           fma(ACC_TYPE(a.z), ACC_TYPE(b.z), fma(ACC_TYPE(a.w), ACC_TYPE(b.w), acc))));
}

// Softmax computation
Pf[r] = FLOAT_TYPE(exp(float(Sf[r][c]) - Mf[r]));
Lf[r] += Pf[r];

// Running maximum
Mf[r] = max(rowmaxf, Moldf);
float eMf = exp(Moldf - Mf[r]);
Lf[r] = eMf*Lf[r];
```

## 3. SPIR-V Instruction Lowering

The Vulkan code is lowered to SPIR-V instructions through the glslang compiler. The key mappings are:

| Vulkan Operation | SPIR-V Instruction | TensorLean Model |
|---|---|---|
| `fma(a, b, c)` | `OpExtInst GLSL.std.450 Fma` (50) | `Op.ffma` → `glslFmaApp` |
| `exp(x)` | `OpExtInst GLSL.std.450 Exp` (27) | `Op.extInst` → `glslApp` |
| `tanh(x)` | `OpExtInst GLSL.std.450 Tanh` (21) | `Op.extInst` → `glslApp` |
| `max(a, b)` | `OpExtInst GLSL.std.450 FMax` (40) | `Op.fext2` → `glslBinApp` |
| `abs(x)` | `OpExtInst GLSL.std.450 FAbs` (4) | `Op.extInst` → `glslApp` |
| `round(x)` | `OpExtInst GLSL.std.450 Round` (1) | `Op.extInst` → `glslApp` |
| `a * b` | `OpFMul` | `Op.fbin .mul` → `floatBin` |
| `a + b` | `OpFAdd` | `Op.fbin .add` → `floatBin` |
| `a - b` | `OpFSub` | `Op.fbin .sub` → `floatBin` |
| `a / b` | `OpFDiv` | `Op.fbin .div` → `floatBin` |
| `a * s` (vector) | `OpVectorTimesScalar` | `Op.vectimescalar` → `Val.mapFScale` |

## 4. Formal Proof Structure

### 4.1 Concrete Semantics (Semantics.lean)

The concrete semantics defines how each SPIR-V instruction executes:

```lean
-- Float arithmetic
def floatBin (op : FOp) (w : Nat) (x y : Int) : Option Int :=
  -- IEEE-754 decode, compute, encode

-- GLSL.std.450 instructions
def glslApp (inst w : Nat) (x : Int) : Option Int :=
  -- Decode operand, apply instruction, encode result

-- Fused multiply-add
def glslFmaApp (w : Nat) (x y z : Int) : Option Int :=
  -- Fused multiply-add with single rounding

-- Vector times scalar
def Val.mapFScale (op : FOp) (w : Nat) : List Val → Int → Option (List Val) :=
  -- Componentwise application of floatBin
```

### 4.2 Symbolic Semantics (Symbolic.lean)

The symbolic semantics mirrors the concrete semantics for symbolic execution:

```lean
-- Symbolic expressions
inductive SymExpr where
  | const (v : Int) (w : Nat)
  | var (id : Id) (w : Nat)
  | add (e1 e2 : SymExpr) (w : Nat)
  | sub (e1 e2 : SymExpr) (w : Nat)
  | mul (e1 e2 : SymExpr) (w : Nat)
  | fadd (e1 e2 : SymExpr) (w : Nat)  -- float add
  | fext (inst : Nat) (e : SymExpr) (w : Nat)  -- GLSL.std.450
  | fext2 (inst : Nat) (e1 e2 : SymExpr) (w : Nat)  -- binary GLSL.std.450
  | ffma (e1 e2 e3 : SymExpr) (w : Nat)  -- fused multiply-add
  | iumin (e1 e2 : SymExpr) (w : Nat)  -- unsigned minimum
  -- ... more constructors

-- Symbolic evaluation
def SymExpr.eval (σ : Id → SymVal) : SymExpr → SymVal
  | .const v w => .int v w
  | .var id w => σ id
  | .add e1 e2 w => intBin IOp.add w (SymExpr.eval σ e1) (SymExpr.eval σ e2)
  | .fadd e1 e2 w => floatBin FOp.add w (SymExpr.eval σ e1) (SymExpr.eval σ e2)
  | .fext inst e w => glslApp inst w (SymExpr.eval σ e)
  | .ffma e1 e2 e3 w => glslFmaApp w (SymExpr.eval σ e1) (SymExpr.eval σ e2) (SymExpr.eval σ e3)
  -- ... more cases
```

### 4.3 Soundness Proofs (Theory.lean, Symbolic.lean)

The soundness proofs establish that the symbolic semantics correctly models the concrete semantics:

```lean
-- Soundness: symbolic step matches concrete step
theorem symFAdd_sound {st : SymState} {σ : Id → SymVal} {c : Config}
    (h : Match σ st c) :
    Match σ' (st.step (.fbin .add ty r a b)) (c.step (.fbin .add ty r a b)) := by
  -- Proof that symbolic fadd matches concrete fadd

-- Frame preservation: non-destination registers unchanged
theorem step_fadd_matchTerms_frame {st : SymState} {σ : Id → SymVal} {c : Config}
    (h : Match σ st c) (hne : r ≠ id) :
    MatchTerms σ' (st.step (.fbin .add ty r a b)) (c.step (.fbin .add ty r a b)) := by
  -- Proof that non-destination registers preserve term correspondence
```

## 5. Correspondence Between Vulkan Code and Formal Proofs

### 5.1 Dot Product

The Vulkan `dot_product` function uses nested `fma` calls:

```glsl
ACC_TYPE dot_product(FLOAT_TYPEV4 a, FLOAT_TYPEV4 b, ACC_TYPE acc) {
    return fma(ACC_TYPE(a.x), ACC_TYPE(b.x), fma(ACC_TYPE(a.y), ACC_TYPE(b.y),
           fma(ACC_TYPE(a.z), ACC_TYPE(b.z), fma(ACC_TYPE(a.w), ACC_TYPE(b.w), acc))));
}
```

This maps to SPIR-V as nested `OpExtInst GLSL.std.450 Fma` instructions, which are modeled in TensorLean as `Op.ffma` with `glslFmaApp`.

### 5.2 Softmax

The Vulkan softmax computation:

```glsl
Pf[r] = FLOAT_TYPE(exp(float(Sf[r][c]) - Mf[r]));
Lf[r] += Pf[r];
```

Maps to SPIR-V as:
1. `OpFSub` for `Sf[r][c] - Mf[r]`
2. `OpExtInst GLSL.std.450 Exp` for `exp(...)`
3. `OpFAdd` for `Lf[r] + Pf[r]`

### 5.3 Running Maximum

The Vulkan running maximum:

```glsl
Mf[r] = max(rowmaxf, Moldf);
float eMf = exp(Moldf - Mf[r]);
Lf[r] = eMf*Lf[r];
```

Maps to SPIR-V as:
1. `OpExtInst GLSL.std.450 FMax` for `max(rowmaxf, Moldf)`
2. `OpFSub` for `Moldf - Mf[r]`
3. `OpExtInst GLSL.std.450 Exp` for `exp(...)`
4. `OpFMul` for `eMf * Lf[r]`

## 6. Known Limitations

### 6.1 Float Precision

The formal proof uses a 64-term Taylor polynomial for `exp`:

```lean
def ratExp (x : ℚ) : ℚ :=
  (List.range 64).foldl (fun s k => s + x ^ k / (k.factorial : ℚ)) 0
```

This is a deterministic approximation, not the correctly-rounded IEEE value. Hardware implementations (NVIDIA SFU, AMD transcendental unit) may have different precision.

### 6.2 GPU-Specific Behavior

- **NVIDIA SFU**: Uses ~22-bit mantissa approximation (error < 2^-22)
- **AMD transcendental unit**: May differ from NVIDIA
- **f16vec4 subgroupShuffleXor**: Known bug on AMD Windows RDNA2 and below

### 6.3 Interval Bounds

Interval arithmetic provides formal bounds for hardware behavior:

```lean
def ratExpInterval (x : ℚ) : ℚ × ℚ :=
  let n := 64
  let s := (List.range n).foldl (fun acc k => acc + x ^ k / (k.factorial : ℚ)) 0
  let err := ratPowNat (abs x) n / (n.factorial : ℚ)
  (s - err, s + err)
```

### 6.4 Hardware Error Bounds

```lean
def nvidia_sfu_exp_error : ℚ := 1 / (2 ^ 22)  -- ~2.4e-7
def amd_transcendental_exp_error : ℚ := 1 / 1000000  -- 1e-6
def hardware_exp_error_bound_final : ℚ := 1 / 1000000  -- conservative
```

## 7. Verification Protocol

Every increment follows the same verification protocol:

1. **Full Build**: `lake -d lean build` → `Build completed successfully (4031 jobs)`
2. **Grep Check**: `grep -rn "sorry\|admit\|TODO\|FIXME" lean/PtxSem/Spirv/` → 0 matches
3. **Axiom Census**: `#print axioms` on all new theorems → only `[propext, Classical.choice, Quot.sound]`, 0 `sorryAx`
4. **Commit & Sync**: Local commit → `sync-from-tensorlean.sh` → PROGRESS.md entry
5. **Push & Merge**: draft push → merge main → liquid check → push main

## 8. References

- **SPIRV_PORT.md**: Complete port assessment and progress
- **vulkan-proof-findings.md**: Known bugs and fixes
- **PROGRESS.md**: Increment history and verification records
- **SPIR-V Specification**: `registry.khronos.org/SPIR-V`
- **GGML Vulkan**: `github.com/ggml-org/llama.cpp` (ggml-vulkan)
