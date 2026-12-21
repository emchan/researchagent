module

public import PtxSem.Spirv.DecodeCheck

@[expose] public section

/-! Compiled entry point for the decode check (the interpreter cannot
resolve cross-module native symbols for `#eval` in this module system;
a native exe links the library's code instead). Run:
`.lake/build/bin/decodeCheck` — outputs the decode result, the faSlice
window search, and `mfa_dump.txt`. -/

def main : IO Unit := PtxSem.Spirv.report
