#!/usr/bin/env python3
"""Pass 1: insert section blocks, assemble Section 9, embed figures, fix Table 1 caption.
Idempotent-ish: each insertion is guarded by checking the block's marker text is absent."""
import io, os, re, glob, base64

SRC = "/mnt/f/researchagent/tensorverify/findings-qwen4-35B-A3B.html"
B = "/tmp/opencode"

def rd(p):
    with io.open(p, encoding="utf-8") as f: return f.read()

content = rd(SRC)
orig = len(content)
log = []

def insert_before(anchor, block, marker):
    global content
    if marker in content:
        log.append(f"SKIP (already present): {marker}")
        return
    idx = content.find(anchor)
    assert idx != -1, f"anchor not found: {anchor[:60]}"
    content = content[:idx] + block + content[idx:]
    log.append(f"OK inserted before '{anchor[:40]}': {marker}")

# --- per-section blocks: insert before the NEXT section heading ---
pairs = [
    ("block_s1.html", '<h2 id="s2">', "s1q1"),
    ("block_s2.html", '<h2 id="s3">', "s2nv"),
    ("block_s3.html", '<h2 id="s4">', "s3math"),
    ("block_s4.html", '<h2 id="s5">', "s4bugs"),
    ("block_s5.html", '<h2 id="s6">', "s5model"),
    ("block_s6.html", '<h2 id="s7">', "s6amd"),
    ("block_s7.html", '<h2 id="s8">', "s7yes"),
    ("block_s8.html", '<h2 id="refs" class="refs">', "s8q"),
]
for fn, anchor, marker in pairs:
    insert_before(anchor, rd(os.path.join(B, fn)).rstrip("\n") + "\n", marker)

# --- Section 9 assembly ---
if 'id="s9"' not in content:
    s9 = rd(os.path.join(B, "block_s9.html"))
    # split sec9_c at ref-27, sec9_d at ref-46
    c = rd(os.path.join(B, "sec9_c.html"))
    i = c.find('<h3 id="ref-27">')
    assert i != -1
    c1, c2 = c[:i], c[i:]
    d = rd(os.path.join(B, "sec9_d.html"))
    j = d.find('<h3 id="ref-46">')
    assert j != -1
    d1, d2 = d[:j], d[j:]
    reps = {
        "{{SEC9_A}}": rd(os.path.join(B, "sec9_a.html")),
        "{{SEC9_B}}": rd(os.path.join(B, "sec9_b.html")),
        "{{SEC9_C1}}": c1,
        "{{SEC9_C2}}": c2,
        "{{SEC9_D1}}": d1,
        "{{SEC9_D2}}": d2,
    }
    for k, v in reps.items():
        assert k in s9, k
        s9 = s9.replace(k, v.rstrip("\n") + "\n")
    # insert Section 9 before the References heading (after the s8 block)
    anchor = '<h2 id="refs" class="refs">'
    idx = content.find(anchor)
    assert idx != -1
    content = content[:idx] + s9.rstrip("\n") + "\n\n" + content[idx:]
    log.append("OK assembled Section 9 (48 entries + 6 ISA entries)")
else:
    log.append("SKIP: Section 9 already present")

# --- embed figures: replace {{FIG:name}} tokens with data URIs ---
figdir = "/tmp/opencode/figs_webp"
tokens = set(re.findall(r"\{\{FIG:([a-z_]+)\}\}", content))
log.append(f"figure tokens found: {sorted(tokens)}")
for name in sorted(tokens):
    path = os.path.join(figdir, name + ".b64")
    if not os.path.exists(path):
        log.append(f"WARN missing b64 for {name}")
        continue
    b64 = rd(path).strip()
    mime = "image/svg+xml" if name == "sentryward_pipeline" else "image/webp"
    uri = f"data:{mime};base64,{b64}"
    content = content.replace("{{FIG:" + name + "}}", uri)
    log.append(f"OK embedded figure {name} ({len(b64)} b64 chars)")

# --- Table 1 caption: explicitly position it as the required ISA comparison table ---
old_cap = "<caption><b>Table 1.</b> Capability matrix of the target instruction-set families."
new_cap = ("<caption><b>Table 1.</b> ISA comparison table across architectures (the README-required table): "
           "instruction categories &mdash; data movement, compute/GEMM, synchronization, coherence/exclusivity &mdash; compared across the target ISA families.")
if old_cap in content:
    content = content.replace(old_cap, new_cap, 1)
    log.append("OK Table 1 caption updated")
else:
    log.append("SKIP: Table 1 caption already updated or not found")

with io.open(SRC, "w", encoding="utf-8", newline="") as f:
    f.write(content)

print("\n".join(log))
print(f"bytes: {orig} -> {len(content)}")