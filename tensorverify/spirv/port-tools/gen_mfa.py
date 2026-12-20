#!/usr/bin/env python3
"""Turn DecodeCheck's mfa_dump.txt (repr of the decoded Module) into a Lean
module defining `mFA_ok : Module`."""
import sys
src, dst = sys.argv[1], sys.argv[2]
body = open(src).read().strip()
assert body.startswith('#[') or body.startswith('['), body[:40]
if body.startswith('['):
    body = '#' + body   # repr of Array prints #[...]; tolerate plain list
with open(dst, 'w') as f:
    f.write('module\n\n')
    f.write('public import PtxSem.Spirv.Syntax\n\n')
    f.write('@[expose] public section\n\nset_option maxHeartbeats 40000000\nset_option maxRecDepth 4000000\n\n')
    f.write('/-! Generated from DecodeCheck\'s mfa_dump.txt (the decoded real\n')
    f.write('   fa_scalar_fp32.spv). Do not edit. -/\n\n')
    f.write('namespace PtxSem.Spirv\n\n')
    f.write('def mFA_ok : Module := ' + body + '\n\n')
    f.write('end PtxSem.Spirv\n')
print('wrote', dst, len(body), 'bytes of module literal')
