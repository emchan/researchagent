module

public import PtxSem.Spirv.Correspondence
public import PtxSem.Spirv.Decode
public import PtxSem.Spirv.FASlice
public import PtxSem.SpvWords
public import PtxSem.MFAdecoded
public meta import PtxSem.Spirv.Decode
public meta import PtxSem.Spirv.FASlice
public meta import PtxSem.SpvWords
public meta import PtxSem.MFAdecoded

@[expose] public section

/-! # First concrete theorems about the real ggml kernel

Shortest-path step1 for `decodeLinked_fa_correspondence`
(`Correspondence.lean`): discharge the *decoder* side on the real
`fa_scalar_fp32.spv` — the word stream in `SpvWords.lean` decodes (by
computation) to the concrete module `MFAdecoded.mFA_ok`, which therefore
inherits bounded control-flow well-formedness from the generic
`decodeLinked_cfResolved`. The remaining obligation is the window-agreement
side (`hagree`), whose raw material `DecodeCheck` records. -/

set_option maxHeartbeats 40000000
set_option maxRecDepth 4000000

namespace PtxSem.Spirv

/-- The decoder accepts the real ggml kernel. Discharged by computation
(native evaluation of `decodeLinked` on the22,510-word stream, then array
equality against the recorded decode result). -/
theorem hdecFA : decodeLinked wsFA = .ok mFA_ok := by native_decide

/-- **Control-flow well-formedness of the real `fa_scalar_fp32.spv`.**
Every branch and merge target of the decoded real module resolves to a label
position — the `exec` driver's `pc := target` precondition — from
`decodeLinked` alone. -/
theorem cfResolved_fa_scalar_fp32 : Module.cfResolved mFA_ok :=
  decodeLinked_cfResolved hdecFA

/-- The bounded exact-window search from `DecodeCheck`, as a Boolean: does
any aligned window of the real module agree with `faSlice` on all of
`i ≤ 37`? -/
def exactWindowExists : Bool :=
  (List.range (mFA_ok.size - 37)).any fun k =>
    (List.range 38).all fun i =>
      decide (mFA_ok[k + i]? = faSlice[i]?)

/-- **Formal negative result: exact window agreement is impossible for the
real module.** No aligned window of the decoded `fa_scalar_fp32.spv`
matches `faSlice` instruction-for-instruction over `i ≤ 37` — the decoder
side is fine, but `hagree` (as stated in `decodeLinked_fa_correspondence`)
cannot hold literally: ggml's preamble and register allocation differ from
the reference slice's. This is the recorded gap, now proved rather than
observed: discharging the correspondence for the real kernel requires the
generalized (renamed / shape-matched) window obligation. -/
theorem noExactWindow_fa_scalar_fp32 : exactWindowExists = false := by
  native_decide

#print axioms PtxSem.Spirv.hdecFA
#print axioms PtxSem.Spirv.cfResolved_fa_scalar_fp32
#print axioms PtxSem.Spirv.noExactWindow_fa_scalar_fp32

end PtxSem.Spirv
