#!/usr/bin/env python3
"""Emit a Lean module holding a .spv file's words as a List Nat literal."""
import struct, sys
src, dst, name = sys.argv[1], sys.argv[2], sys.argv[3]
data = open(src, 'rb').read()
assert len(data) % 4 == 0 and data[:4] == b'\x03\x02\x23\x07', 'not SPIR-V (LE)'
words = struct.unpack('<%dI' % (len(data)//4), data)
with open(dst, 'w') as f:
    f.write('module\n\npublic import PtxSem.Spirv.Decode\n\n@[expose] public section\n\n')
    f.write('/-! Generated from `%s` (%d words). Do not edit. -/\n' % (src, len(words)))
    f.write('namespace PtxSem.Spirv\n\n')
    f.write('def %s : List Nat :=\n  [' % name)
    line = []
    for i, w in enumerate(words):
        line.append(str(w))
        if len(line) == 20:
            f.write('\n    ' + ', '.join(line) + ',')
            line = []
    if line:
        f.write('\n    ' + ', '.join(line))
    f.write('\n  ]\n\nend PtxSem.Spirv\n')
print('wrote %s: %d words' % (dst, len(words)))
