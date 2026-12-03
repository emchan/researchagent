#!/usr/bin/env python3
"""Regenerate Panel B (project x backend coverage) for docs/infographic.png.

Reads findings.db and writes docs/.infographic/panel_b.html (the HTML that headless
Chromium screenshots into the infographic). Usage:  python3 docs/.infographic/make_panel_b.py
"""
import sqlite3, collections, os

BASE = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
DB = os.path.join(BASE, "findings.db")
OUT = os.path.join(BASE, "docs/.infographic/panel_b.html")

CUDA_BE = {"cuda"}
AMBER_BE = {"triton", "cpu"}

c = sqlite3.connect(DB)
data = collections.defaultdict(collections.Counter)
for proj, backend in c.execute("select project, backend from findings"):
    data[proj][backend] += 1

order = ["cuda", "rocm", "sycl", "xpu", "oneapi", "ipex", "amx", "vulkan", "opencl", "metal",
         "webgpu", "dml", "cpu", "triton", "tpu", "npu", "hpu", "neuron", "musa", "mlu",
         "onnx", "openvino"]
present = collections.Counter()
for v in data.values():
    for b, n in v.items():
        present[b] += n
cols = [b for b in order if b in present] + sorted(b for b in present if b not in order)
maxn = max(max(v.values()) for v in data.values())

rows = []
for proj in sorted(data, key=lambda p: -sum(data[p].values())):
    cells = []
    for b in cols:
        n = data[proj][b]
        if n == 0:
            cells.append('<td class=zero></td>')
            continue
        a = 0.18 + 0.82 * (n / maxn) ** 0.65
        if b in CUDA_BE:
            hue = 205
        elif b in AMBER_BE:
            hue = 35
        else:
            hue = 145
        light = int(92 - a * 44)
        color = "#fff" if a > 0.62 else "#0f172a"
        cells.append(f'<td style="background:hsl({hue},68%,{light}%);color:{color}">{n}</td>')
    rows.append(f"<tr><th>{proj}</th>{''.join(cells)}<td class=tot>{sum(data[proj].values())}</td></tr>")

th = "".join(f"<th class=bh>{b}</th>" for b in cols)
html = f"""<!doctype html><meta charset=utf8><style>
body{{margin:0;background:#fff;font-family:DejaVu Sans,Arial,sans-serif;color:#0f172a;padding:16px 20px}}
p.n{{font-size:16px;color:#475569;margin:2px 0 10px}}
table{{border-collapse:collapse;font-size:19px}}
th{{padding:7px 11px;font-weight:600;text-align:left;background:#f1f5f9;border:1px solid #cbd5e1}}
td{{padding:7px 12px;border:1px solid #dbe3ec;text-align:center;min-width:52px}}
th.bh{{writing-mode:vertical-rl;transform:rotate(180deg);text-align:left;font-size:17px;max-height:120px}}
td.zero{{background:#fafbfc}}
td.tot{{background:#e2e8f0;font-weight:700}}
</style>
<p class=n>Blue = CUDA (the CUDA-feature/bug-fix category) · green = non-CUDA backends · amber = portable codegen (Triton) / CPU. Cell = number of commit findings.</p>
<table><tr><th>project</th>{th}<th>total</th></tr>{''.join(rows)}</table>
"""
open(OUT, "w").write(html)
print(f"wrote {OUT}: {len(rows)} projects x {len(cols)} backends, max cell {maxn}")
