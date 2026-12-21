#!/usr/bin/env python3
"""Compile ggml's full Vulkan shader-variant matrix (1,791 shipping
variants) to SPIR-V with the recipe ggml itself uses, for corpus decoding
by the TensorLean SPIR-V port.

Recipe mirrors ggml-vulkan-shaderc.cpp / vulkan-shaders-gen.cpp:
  - target: vulkan1.2 (SPIR-V1.5), or vulkan1.3 (SPIR-V1.6) when the
    variant's spv16 flag is set (cm2 / gated_delta_net cm1)
  - defines: K=V lines from the generated variant recipe
  - includes: glslang needs `#extension GL_GOOGLE_include_directive`
    declared (glslc/shaderc enable includes implicitly) — injected after
    `#version` when the source uses #include; preprocessor-only
  - deviation (same as producer/fetch_and_build.sh): no spirv-opt -O
    (not shipped with glslang) — instruction *counts* differ, the opcode
    set does not
"""
import os, re, subprocess, sys, concurrent.futures, collections

VDIR = "/home/opencode/build/ggml/src/ggml-vulkan/vulkan-shaders"
GEN = "/home/opencode/build/ggml/build/src/ggml-vulkan/ggml-vulkan-shader-variants.cpp"
TOOL = "/home/opencode/emchan/researchagent/tensorverify/spirv/producer/toolchain/bin/glslangValidator"
OUT = "/home/opencode/build/shader-corpus"

os.makedirs(OUT + "/src", exist_ok=True)

# --- parse the generated variant recipes -----------------------------------
text = open(GEN).read()
variants = []
for m in re.finditer(r'const char (\w+)_data\[\] = "(.*?)";', text, re.S):
    body = m.group(2).encode().decode('unicode_escape')
    lines = body.split('\n')
    head = lines[0].split()
    if len(head) != 3:
        continue
    name, source, spv16 = head[0], head[1], head[2]
    defines = [l for l in lines[1:] if '=' in l]
    variants.append((name, source, spv16 == '1', defines))
print(f"parsed {len(variants)} variants", flush=True)

def compile_one(v):
    name, source, spv16, defines = v
    src_path = os.path.join(VDIR, source)
    if not os.path.exists(src_path):
        return (name, f"missing source {source}")
    src = open(src_path).read()
    if '#include' in src and 'GL_GOOGLE_include_directive' not in src:
        i = src.find('\n')
        src = src[:i+1] + '#extension GL_GOOGLE_include_directive : require\n' + src[i+1:]
    tmp = os.path.join(OUT, "src", name + ".comp")
    open(tmp, 'w').write(src)
    out = os.path.join(OUT, name + ".spv")
    cmd = [TOOL, "--target-env", "vulkan1.3" if spv16 else "vulkan1.2",
           "-S", "comp", "-I" + VDIR] + ["-D" + d for d in defines] + [tmp, "-o", out]
    r = subprocess.run(cmd, capture_output=True, text=True)
    if r.returncode != 0 or not os.path.exists(out):
        err = (r.stderr or r.stdout).strip().split('\n')
        return (name, "COMPILE_FAIL: " + " | ".join(err[:3]))
    return (name, None)

fails = []
ok = 0
with concurrent.futures.ThreadPoolExecutor(max_workers=8) as ex:
    for name, err in ex.map(compile_one, variants):
        if err:
            fails.append((name, err))
        else:
            ok += 1
print(f"compiled OK: {ok}, failed: {len(fails)}", flush=True)
kinds = collections.Counter(e.split(':')[0] + (' ' + e.split(' ')[1] if e.startswith('COMPILE_FAIL') else '')
                            for _, e in fails)
for name, err in fails[:25]:
    print(f"  FAIL {name}: {err[:220]}")
open(OUT + "/compile-failures.txt", 'w').write(
    '\n'.join(f"{n}\t{e}" for n, e in fails))
print(f"wrote {OUT}/compile-failures.txt")
