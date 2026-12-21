module

public import PtxSem.Spirv.Decode

@[expose] public section

/-! # Corpus check: decode every shader in ggml's shipping variant matrix

Runs `decodeLinked` (the same pipeline `decodeLinked_fa_correspondence`
uses — every file that decodes also inherits `decodeLinked_cfResolved`
unconditionally) over the SPIR-V compiled from ggml's1,791 Vulkan shader
variants with ggml's own recipe (`/home/opencode/build/shader_corpus_build.py`;
names in `<corpus>/manifest.txt`). Per-file `FAIL` lines are candidate
model gaps (or genuinely out-of-subset constructs); the summary is the
port's acceptance rate against shipping code. -/

namespace PtxSem.Spirv

set_option maxHeartbeats 40000000
set_option maxRecDepth 4000000

/-- Little-endian bytes → words (SPIR-V words are a multiple of4 bytes). -/
def bytesToWords (bs : Array UInt8) : List Nat :=
  let n := bs.size / 4
  let word (i : Nat) : Nat :=
    (bs[4 * i]!).toNat
      ||| ((bs[4 * i + 1]!).toNat <<< 8)
      ||| ((bs[4 * i + 2]!).toNat <<< 16)
      ||| ((bs[4 * i + 3]!).toNat <<< 24)
  (List.range n).map word

def checkFile (dir : String) (name : String) : IO (String × Bool) := do
  let bs ← IO.FS.readBinFile (System.FilePath.mk (dir ++ "/" ++ name))
  if bs.size < 20 || bs.data[0]! != 0x03 || bs.data[1]! != 0x02
       || bs.data[2]! != 0x23 || bs.data[3]! != 0x07 then
    pure (s!"FAIL {name}: bad SPIR-V magic", false)
  else
    match decodeLinked (bytesToWords bs.data) with
    | .ok m => pure (s!"OK {name} {m.size}", true)
    | .error e => pure (s!"FAIL {name}: {e}", false)

def corpusReport : IO Unit := do
  let dir := "/home/opencode/build/shader-corpus"
  let manifest ← IO.FS.readFile (System.FilePath.mk (dir ++ "/manifest.txt"))
  let names := (manifest.splitOn "\n").filter (fun s => !s.isEmpty)
  let mut ok : Nat := 0
  let mut fail : Nat := 0
  for name in names do
    let (line, good) ← checkFile dir name
    IO.println line
    if good then ok := ok + 1 else fail := fail + 1
  IO.println s!"SUMMARY: {names.length} files, {ok} decoded OK, {fail} FAILED"

end PtxSem.Spirv

def main : IO Unit := PtxSem.Spirv.corpusReport
