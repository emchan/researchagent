#!/usr/bin/env python3
"""Minimal SPIR-V inspector: capabilities, extensions, entry point, spec constants."""
import struct, sys

# opcodes we care about
OP_CAPABILITY, OP_EXTENSION, OP_ENTRYPOINT = 17, 10, 15
OP_DECORATE = 71
OP_SPEC_TRUE, OP_SPEC_FALSE, OP_SPEC_CONST, OP_SPEC_CONSTOP = 48, 49, 50, 51
SPECID = 1

def u32s(data):
    return struct.unpack('<%dI' % (len(data) // 4), data)

def strings(words, start, end):
    out, i = [], start
    while i < end:
        b = b''
        while words[i]:
            b += struct.pack('<I', words[i]); i += 1
        i += 1
        out.append(b.rstrip(b'\0').decode('utf8', 'replace'))
    return out

def main(path):
    data = open(path, 'rb').read()
    words = u32s(data)
    assert words[0] == 0x07230203, 'not SPIR-V'
    caps, exts, eps, specs = [], [], [], {}
    bound = words[3]
    i = 5
    while i < len(words):
        w = words[i]
        op, ln = w & 0xFFFF, w >> 16
        if ln == 0:
            break
        body = words[i+1:i+ln]
        if op == OP_CAPABILITY:
            caps.append(body[0])
        elif op == OP_EXTENSION:
            exts.append(''.join(chr(b) for w4 in body for b in struct.pack('<I', w4)).rstrip('\0'))
        elif op == OP_ENTRYPOINT:
            eps.append((body[0], strings(words, i+3, i+ln)))
        elif op == OP_DECORATE and len(body) >= 2 and body[1] == SPECID:
            specs.setdefault(body[0], {})['id'] = body[2]
        elif op in (OP_SPEC_TRUE, OP_SPEC_FALSE):
            specs.setdefault(body[0], {})['def'] = 1 if op == OP_SPEC_TRUE else 0
        elif op == OP_SPEC_CONST:
            specs.setdefault(body[0], {})['def'] = body[2]
        elif op == OP_SPEC_CONSTOP:
            specs.setdefault(body[0], {})['def'] = 'op'
        i += ln
    print(f'== {path}')
    print('  entry:', eps)
    print('  capabilities:', caps)
    print('  extensions:', exts)
    sp = sorted(((v.get('id'), v.get('def')) for v in specs.values() if 'id' in v))
    print('  spec constants (id, default):', sp)

for p in sys.argv[1:]:
    main(p)
