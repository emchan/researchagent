#!/usr/bin/env python3
"""Generate the SVG figures for Academy Ch.9 (textbook CPUs: MIPS/RISC-V) and
Ch.10 (textbook open-source GPU: Vortex). Output goes to academy/assets/.

Style matches the existing hand-authored figures (fig-cpu-memory.svg et al.):
same font stack, palette (.box/.acc/.warn/.lat), arrow marker, light background.
Run:  python3 academy/helpers/make_ch9_10_figs.py
"""
import os

OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "assets")
OUT = os.path.normpath(OUT)

STYLE = (
    '<style>text{font-family:Segoe UI,DejaVu Sans,Arial,sans-serif}'
    '.t{font-size:15px;font-weight:600;fill:#1f3b5c}'
    '.b{font-size:12px;fill:#0f172a}'
    '.s{font-size:11px;fill:#475569}'
    '.box{fill:#e8f0fb;stroke:#1f3b5c;stroke-width:1.3}'
    '.acc{fill:#d8f3e3;stroke:#2d6a4f;stroke-width:1.3}'
    '.warn{fill:#fde8d7;stroke:#b45309;stroke-width:1.3}'
    '.lat{fill:#f3e8ff;stroke:#7c3aed;stroke-width:1.2}'
    '.grey{fill:#eef2f6;stroke:#94a3b8;stroke-width:1.2}'
    '.arr{stroke:#1f3b5c;stroke-width:1.4;fill:none;marker-end:url(#a)}'
    '.arrg{stroke:#64748b;stroke-width:1.3;fill:none;marker-end:url(#ag)}</style>'
)
DEFS = (
    '<defs>'
    '<marker id="a" viewBox="0 0 10 10" refX="9" refY="5" markerWidth="7" markerHeight="7" orient="auto">'
    '<path d="M0,0 L10,5 L0,10 z" fill="#1f3b5c"/></marker>'
    '<marker id="ag" viewBox="0 0 10 10" refX="9" refY="5" markerWidth="7" markerHeight="7" orient="auto">'
    '<path d="M0,0 L10,5 L0,10 z" fill="#64748b"/></marker>'
    '</defs>'
)


def esc(s):
    return s.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;")


def svg(w, h, label, body):
    return (
        f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {w} {h}" width="{w}" height="{h}" '
        f'role="img" aria-label="{esc(label)}">\n{STYLE}\n{DEFS}\n'
        f'<rect x="0" y="0" width="{w}" height="{h}" rx="10" fill="#f8fafc" stroke="#dbe3ec"/>\n'
        + body + "\n</svg>\n"
    )


def T(x, y, s, cls="b", anchor="start", weight=None):
    w = f' font-weight="{weight}"' if weight else ""
    return f'<text class="{cls}" x="{x}" y="{y}" text-anchor="{anchor}"{w}>{esc(s)}</text>'


def R(x, y, w, h, cls="box", rx=8):
    return f'<rect class="{cls}" x="{x}" y="{y}" width="{w}" height="{h}" rx="{rx}"/>'


def ARROW(d, cls="arr"):
    return f'<path class="{cls}" d="{d}"/>'


def write(name, content):
    p = os.path.join(OUT, name)
    with open(p, "w", encoding="utf-8") as f:
        f.write(content)
    print("wrote", p, len(content), "bytes")


# ----------------------------------------------------------------------------
# Ch.9 Fig 1: five-stage pipeline timing chart (MIPS & RISC-V), + delay slot
# ----------------------------------------------------------------------------
def fig_pipeline():
    W, H = 940, 360
    b = []
    b.append(T(18, 26, "The classic five-stage integer pipeline (MIPS and RISC-V)", "t"))
    stages = ["IF", "ID", "EX", "MEM", "WB"]
    stage_cls = ["box", "grey", "acc", "warn", "lat"]
    stage_fill = {"box": "#e8f0fb", "grey": "#eef2f6", "acc": "#d8f3e3", "warn": "#fde8d7", "lat": "#f3e8ff"}
    n_cycles = 10
    cw, ch = 78, 40
    x0, y0 = 90, 86
    # cycle header
    for c in range(n_cycles):
        b.append(T(x0 + c * cw + cw / 2, y0 - 12, f"c{c+1}", "s", "middle"))
    # instruction rows
    instrs = ["I1", "I2", "I3", "I4", "I5"]
    for i, name in enumerate(instrs):
        y = y0 + i * ch
        b.append(T(x0 - 12, y + ch / 2 + 4, name, "b", "end", "600"))
        for j in range(5):
            col = i + j  # stage j of instruction i runs in cycle i+j+1
            x = x0 + col * cw
            cls = stage_cls[j]
            b.append(R(x + 2, y + 3, cw - 4, ch - 6, cls, rx=6))
            b.append(T(x + cw / 2, y + ch / 2 + 4, stages[j], "s", "middle", "600"))
    # stage legend
    lx = x0
    ly = y0 + 5 * ch + 26
    legend = [("IF fetch", "box"), ("ID decode / read regs", "grey"), ("EX execute / ALU", "acc"),
              ("MEM load-store", "warn"), ("WB write back", "lat")]
    for k, (lab, cls) in enumerate(legend):
        xx = lx + k * 178
        b.append(R(xx, ly - 12, 16, 16, cls, rx=4))
        b.append(T(xx + 22, ly, lab, "s"))
    # forwarding note
    ny = ly + 30
    b.append(ARROW(f"M{x0 + 2*cw + cw/2},{y0 + 2*ch + 6} L{x0 + 4*cw + cw/2},{y0 + 1*ch + ch - 4}"))
    b.append(T(x0 + 3 * cw, y0 + 1 * ch + ch + 16, "forwarding: EX result feeds a later instruction's EX without waiting for WB", "s", "middle"))
    b.append(T(18, H - 16, "MIPS adds branch delay slots (the instruction after a branch always runs); RISC-V branches are PC-relative with no delay slot.", "s"))
    return svg(W, H, "Five-stage pipeline timing chart", "\n".join(b))


# ----------------------------------------------------------------------------
# Ch.9 Fig 2: instruction encoding — MIPS R/I/J vs RISC-V R/I/S/B/U/J
# ----------------------------------------------------------------------------
def fig_formats():
    W, H = 940, 330
    b = []
    b.append(T(18, 26, "Instruction encoding: 32-bit fields", "t"))

    def bitrow(y, label, fields, total=32):
        # fields: list of (name, bits, cls)
        b.append(T(18, y + 16, label, "b", "start", "600"))
        x = 150
        for (name, bits, cls) in fields:
            w = bits * (760 / total)
            b.append(R(x, y, w - 2, 26, cls, rx=4))
            b.append(T(x + w / 2, y + 17, name, "s", "middle"))
            x += w

    # MIPS
    bitrow(56, "MIPS R", [("opcode", 6, "box"), ("rs", 5, "grey"), ("rt", 5, "grey"),
                            ("rd", 5, "acc"), ("shamt", 5, "warn"), ("funct", 6, "lat")])
    bitrow(92, "MIPS I", [("opcode", 6, "box"), ("rs", 5, "grey"), ("rt", 5, "acc"), ("immediate (16)", 16, "warn")])
    bitrow(128, "MIPS J", [("opcode", 6, "box"), ("index / target (26)", 26, "warn")])
    # RISC-V
    bitrow(176, "RISC-V R", [("opcode", 7, "box"), ("rd", 5, "acc"), ("funct3", 3, "grey"),
                               ("rs1", 5, "grey"), ("rs2", 5, "grey"), ("funct7", 7, "lat")])
    bitrow(212, "RISC-V I", [("opcode", 7, "box"), ("rd", 5, "acc"), ("funct3", 3, "grey"),
                               ("rs1", 5, "grey"), ("immediate (12)", 12, "warn")])
    bitrow(248, "RISC-V S", [("opcode", 7, "box"), ("imm[4:0]", 5, "warn"), ("funct3", 3, "grey"),
                               ("rs1", 5, "grey"), ("rs2", 5, "grey"), ("imm[11:5]", 5, "warn")])
    bitrow(284, "RISC-V B / U / J", [("opcode", 7, "box"), ("immediate (12/20/20 bits, scrambled)", 25, "warn")])
    b.append(T(18, H - 16, "Same RISC-V opcode width; S/B/U/J scatter the immediate across bits so a single 32-bit word stays aligned.", "s"))
    return svg(W, H, "Instruction encoding bit fields", "\n".join(b))


# ----------------------------------------------------------------------------
# Ch.9 Fig 3: RISC-V modular ISA — base + extensions
# ----------------------------------------------------------------------------
def fig_riscv_modules():
    W, H = 940, 300
    b = []
    b.append(T(18, 26, "RISC-V is modular: one base integer ISA + optional extensions", "t"))
    # base
    b.append(R(30, 60, 250, 60, "box", rx=10))
    b.append(T(155, 86, "Base integer ISA", "b", "middle", "600"))
    b.append(T(155, 106, "RV32I / RV64I / RV128I", "s", "middle"))
    b.append(T(155, 122, "~40 instructions; x0 hardwired to 0", "s", "middle"))
    # extensions row
    exts = [("M", "Integer multiply/divide", "acc"), ("A", "Atomic (LR/SC, AMO)", "acc"),
            ("F", "Single-precision FP", "warn"), ("D", "Double-precision FP", "warn"),
            ("C", "Compressed 16-bit", "lat"), ("V", "Vector", "lat")]
    ex = 310
    for (letter, desc, cls) in exts:
        b.append(R(ex, 60, 92, 60, cls, rx=10))
        b.append(T(ex + 46, 86, letter, "b", "middle", "700"))
        b.append(T(ex + 46, 106, desc.split(" ")[0], "s", "middle"))
        b.append(T(ex + 46, 120, " ".join(desc.split(" ")[1:]) or "", "s", "middle"))
        ex += 100
    # example combos
    b.append(T(30, 168, "Common combos", "b", "start", "600"))
    combos = [("RV64GC", "= RV64 + G (IMAFD) + C — the general-purpose 64-bit RISC-V core"),
              ("RV32IMC", "= RV32 + multiply + compressed — typical microcontroller"),
              ("RV64GCV", "= adds the V vector extension — AI/HPC RISC-V accelerators")]
    cy = 190
    for (name, desc) in combos:
        b.append(R(30, cy - 16, 130, 24, "grey", rx=6))
        b.append(T(95, cy, name, "b", "middle", "600"))
        b.append(T(175, cy, desc, "s"))
        cy += 34
    b.append(T(18, H - 16, "No fixed extension order, no legacy encodings: any combination is legal, which is why RISC-V cores range from MCU to server.", "s"))
    return svg(W, H, "RISC-V modular ISA", "\n".join(b))


# ----------------------------------------------------------------------------
# Ch.9 Fig 4: CPU datapath with forwarding
# ----------------------------------------------------------------------------
def fig_datapath():
    W, H = 940, 320
    b = []
    b.append(T(18, 26, "A minimal datapath: registers, ALU, and the paths that make it fast", "t"))
    # PC
    b.append(R(30, 70, 90, 44, "grey")); b.append(T(75, 96, "PC", "b", "middle", "600"))
    # Instruction memory
    b.append(R(160, 70, 120, 44, "box")); b.append(T(220, 90, "Instruction", "s", "middle"))
    b.append(T(220, 104, "memory", "s", "middle"))
    # Register file
    b.append(R(330, 60, 130, 64, "acc")); b.append(T(395, 84, "Register file", "b", "middle", "600"))
    b.append(T(395, 102, "32 × 32/64-bit", "s", "middle"))
    # ALU
    b.append(R(510, 70, 100, 44, "warn")); b.append(T(560, 96, "ALU", "b", "middle", "600"))
    # Data memory
    b.append(R(660, 70, 120, 44, "lat")); b.append(T(720, 90, "Data memory", "s", "middle"))
    b.append(T(720, 104, "(load/store)", "s", "middle"))
    # writeback mux
    b.append(R(510, 170, 100, 40, "grey")); b.append(T(560, 194, "writeback", "s", "middle"))
    # arrows
    b.append(ARROW("M120,92 L160,92"))
    b.append(ARROW("M280,92 L330,92"))
    b.append(ARROW("M460,92 L510,92"))
    b.append(ARROW("M610,92 L660,92"))
    # register writeback path
    b.append(ARROW("M720,114 L720,190 L610,190"))
    b.append(ARROW("M510,190 L460,190 L460,124"))
    # ALU result to memory / writeback
    b.append(ARROW("M560,114 L560,170"))
    # forwarding arc
    b.append(ARROW("M395,124 L395,150 L560,150 L560,170", "arrg"))
    b.append(T(470, 146, "forwarding (bypass) paths", "s", "middle"))
    # hazard note
    b.append(T(30, 250, "Hazards: a load followed immediately by a use needs a stall or a bypass network;", "s"))
    b.append(T(30, 268, "a branch needs prediction or a delay slot (MIPS) to keep the pipeline full.", "s"))
    b.append(T(18, H - 16, "RISC-V dropped condition codes and delay slots; comparisons write a register (slt), keeping the datapath uniform.", "s"))
    return svg(W, H, "CPU datapath with forwarding", "\n".join(b))


# ----------------------------------------------------------------------------
# Ch.10 Fig 1: Vortex system stack
# ----------------------------------------------------------------------------
def fig_vortex_system():
    W, H = 940, 340
    b = []
    b.append(T(18, 26, "Vortex: a full-stack open RISC-V GPU, from simulator to FPGA", "t"))
    # host
    b.append(R(30, 70, 150, 60, "grey")); b.append(T(105, 94, "Host CPU", "b", "middle", "600"))
    b.append(T(105, 112, "OpenCL / Vulkan / HIP", "s", "middle"))
    # PCIe
    b.append(R(210, 82, 90, 36, "warn")); b.append(T(255, 104, "PCIe", "s", "middle", "600"))
    # command processor
    b.append(R(330, 70, 130, 60, "acc")); b.append(T(395, 94, "Command proc (AFU)", "b", "middle", "600"))
    b.append(T(395, 112, "kernel dispatch", "s", "middle"))
    # FPGA box
    b.append(R(490, 56, 420, 250, "box", rx=12))
    b.append(T(500, 76, "FPGA (Arria 10 / Stratix 10 / Alveo)", "s", "start", "600"))
    # core cluster
    b.append(R(510, 92, 250, 120, "grey", rx=8))
    b.append(T(515, 108, "Core cluster (N RISC-V GPU cores)", "s", "start", "600"))
    # cores
    for k in range(4):
        cx = 525 + k * 58
        b.append(R(cx, 118, 50, 40, "acc", rx=6))
        b.append(T(cx + 25, 136, "core", "s", "middle"))
        b.append(T(cx + 25, 150, "L1+shmem", "s", "middle"))
    b.append(T(515, 176, "each core: 5-stage in-order RISC-V + SIMT hardware", "s"))
    # L2/L3 + memory
    b.append(R(780, 92, 110, 50, "warn", rx=8)); b.append(T(835, 112, "L2 / L3", "s", "middle", "600"))
    b.append(T(835, 128, "shared cache", "s", "middle"))
    b.append(R(780, 152, 110, 50, "lat", rx=8)); b.append(T(835, 172, "Global mem", "s", "middle", "600"))
    b.append(T(835, 188, "DDR / HBM", "s", "middle"))
    # arrows
    b.append(ARROW("M180,100 L210,100"))
    b.append(ARROW("M300,100 L330,100"))
    b.append(ARROW("M460,100 L490,100"))
    b.append(ARROW("M760,117 L780,117"))
    b.append(ARROW("M760,177 L780,177"))
    # backends
    b.append(T(30, 250, "Backends (one driver script): simx C++ cycle simulator  ·  RTL simulator  ·  physical Xilinx/Altera FPGA", "s"))
    b.append(T(30, 268, "Scale: up to 32–64 cores on a single FPGA (~200–250 MHz); configurable cores, warps, threads, ALUs.", "s"))
    b.append(T(18, H - 16, "Vortex extends RISC-V with only six new instructions, so stock RISC-V compilers/toolchains still work.", "s"))
    return svg(W, H, "Vortex system stack", "\n".join(b))


# ----------------------------------------------------------------------------
# Ch.10 Fig 2: SIMT execution + divergence (split/join, IPDOM)
# ----------------------------------------------------------------------------
def fig_vortex_simt():
    W, H = 940, 330
    b = []
    b.append(T(18, 26, "SIMT execution: one wavefront scheduler, many threads, hardware divergence handling", "t"))
    # wavefront scheduler
    b.append(R(30, 60, 200, 90, "acc", rx=10))
    b.append(T(130, 84, "Wavefront scheduler", "b", "middle", "600"))
    b.append(T(130, 102, "active/stalled/barrier masks", "s", "middle"))
    b.append(T(130, 118, "per-wavefront PC + thread mask", "s", "middle"))
    b.append(T(130, 134, "IPDOM stack (divergence)", "s", "middle"))
    # threads in a wavefront
    b.append(R(270, 60, 300, 90, "box", rx=10))
    b.append(T(420, 80, "Wavefront = 32/64 threads", "s", "middle", "600"))
    for k in range(8):
        tx = 285 + k * 34
        b.append(R(tx, 92, 26, 26, "grey" if k % 3 == 0 else "acc", rx=4))
        b.append(T(tx + 13, 109, f"t{k}", "s", "middle"))
    b.append(T(420, 136, "same instruction, different data (thread mask picks active lanes)", "s", "middle"))
    # divergence
    b.append(R(610, 60, 300, 90, "warn", rx=10))
    b.append(T(760, 80, "split / join (control divergence)", "s", "middle", "600"))
    b.append(T(760, 100, "split pushes mask + path onto IPDOM stack;", "s", "middle"))
    b.append(T(760, 116, "join pops it and reconverges.", "s", "middle"))
    b.append(T(760, 132, "Divergent branches serialize — the crowd follows one path at a time.", "s", "middle"))
    # arrows
    b.append(ARROW("M230,105 L270,105"))
    b.append(ARROW("M570,105 L610,105"))
    # six instructions
    b.append(T(30, 190, "The six ISA extensions that make SIMT work:", "b", "start", "600"))
    ins = [("wspawn", "activate a number of wavefronts at a PC"),
           ("tmc", "set the active thread mask"),
           ("split", "push divergence state (IPDOM)"),
           ("join", "pop + reconverge"),
           ("bar", "wavefront barrier (local/global scope)"),
           ("tex", "texture sample/filter (graphics)")]
    ix, iy = 30, 210
    for k, (nm, desc) in enumerate(ins):
        col = k % 3
        row = k // 3
        xx = 30 + col * 300
        yy = 214 + row * 34
        b.append(R(xx, yy - 16, 80, 24, "lat", rx=6))
        b.append(T(xx + 40, yy, nm, "b", "middle", "600"))
        b.append(T(xx + 90, yy, desc, "s"))
    b.append(T(18, H - 16, "Compare: NVIDIA calls this a warp + reconvergence stack; AMD a wavefront. Vortex makes the mechanism explicit in the ISA.", "s"))
    return svg(W, H, "Vortex SIMT execution and divergence", "\n".join(b))


# ----------------------------------------------------------------------------
# Ch.10 Fig 3: memory hierarchy — Vortex vs commercial GPU
# ----------------------------------------------------------------------------
def fig_vortex_memory():
    W, H = 940, 300
    b = []
    b.append(T(18, 26, "Memory hierarchy: Vortex mirrors the commercial GPU layout", "t"))
    # Vortex column
    b.append(T(120, 56, "Vortex (per core → global)", "b", "middle", "600"))
    vortex = [("Registers (per thread)", "acc", "~0 cyc"),
              ("L1 I/D cache + shared memory / scratchpad", "box", "on-chip"),
              ("L2 (cluster-shared)", "warn", "cluster"),
              ("L3 (optional)", "warn", "cluster"),
              ("Global memory (DDR / HBM)", "lat", "off-chip")]
    vy = 70
    widths = [180, 260, 220, 200, 300]
    for k, (lab, cls, note) in enumerate(vortex):
        w = widths[k]
        x = 120 - w / 2
        b.append(R(x, vy, w, 30, cls, rx=6))
        b.append(T(120, vy + 19, lab, "s", "middle"))
        b.append(T(120 + w / 2 + 8, vy + 19, note, "s"))
        vy += 38
    # commercial column
    b.append(T(640, 56, "NVIDIA / AMD GPU", "b", "middle", "600"))
    comm = [("Registers (per thread)", "acc", "~0 cyc"),
            ("Shared memory / LDS (per SM/CU block)", "box", "on-chip"),
            ("L1 / L2 (per SM or GPU-wide)", "warn", "on-chip"),
            ("Global memory: GDDR / HBM", "lat", "off-chip")]
    cy = 70
    cwidths = [180, 280, 240, 280]
    for k, (lab, cls, note) in enumerate(comm):
        w = cwidths[k]
        x = 640 - w / 2
        b.append(R(x, cy, w, 30, cls, rx=6))
        b.append(T(640, cy + 19, lab, "s", "middle"))
        b.append(T(640 + w / 2 + 8, cy + 19, note, "s"))
        cy += 38
    # correspondence arrows
    b.append(ARROW("M300,85 L470,85", "arrg"))
    b.append(ARROW("M380,123 L500,123", "arrg"))
    b.append(ARROW("M360,161 L520,161", "arrg"))
    b.append(ARROW("M420,199 L500,199", "arrg"))
    b.append(T(18, H - 16, "Same ideas as Ch.2: coalescing, occupancy, and a wide fast memory feed the crowd; Vortex just lets you see (and change) every level.", "s"))
    return svg(W, H, "Vortex vs commercial GPU memory hierarchy", "\n".join(b))


# ----------------------------------------------------------------------------
# Ch.10 Fig 4: terminology map across vendors
# ----------------------------------------------------------------------------
def fig_terminology():
    W, H = 940, 320
    b = []
    b.append(T(18, 26, "One idea, many names: the GPU vocabulary across vendors", "t"))
    cols = ["Concept", "Vortex (RISC-V)", "NVIDIA", "AMD", "Intel", "Qualcomm/Apple"]
    colx = [20, 170, 360, 520, 660, 800]
    colw = [140, 180, 150, 130, 130, 130]
    # header
    for k, c in enumerate(cols):
        b.append(R(colx[k], 50, colw[k] - 4, 30, "box", rx=6))
        b.append(T(colx[k] + colw[k] / 2, 70, c, "s", "middle", "600"))
    rows = [
        ("Thread group", "wavefront", "warp (32)", "wavefront (64)", "SIMT-8 / XVE", "SIMT group"),
        ("Per-group PC/mask", "wavefront sched + IPDOM", "warp scheduler + reconvergence", "wavefront + LDS", "EU scheduler", "—"),
        ("On-chip scratch", "shared memory / shmem", "shared memory (SM)", "LDS (CU)", "SLM (Xe)", "tile memory"),
        ("Compute block", "GPU core (RISC-V)", "SM", "CU / compute unit", "Xe core", "GPU core"),
        ("Vector width", "RISC-V V ext", "Tensor/RT cores + SIMT", "Matrix cores (CDNA)", "XMX (Xe)", "ANE/Metal"),
        ("Global memory", "DDR / HBM", "GDDR / HBM", "GDDR / HBM", "GDDR / HBM", "LPDDR (unified)"),
        ("API", "OpenCL 1.2 / Vulkan / HIP", "CUDA", "ROCm / HIP", "oneAPI / SYCL", "Metal"),
    ]
    ry = 88
    for r, row in enumerate(rows):
        shade = "grey" if r % 2 == 0 else "box"
        for k, cell in enumerate(row):
            b.append(R(colx[k], ry, colw[k] - 4, 28, shade if k == 0 else "grey", rx=4))
            b.append(T(colx[k] + colw[k] / 2, ry + 18, cell, "s", "middle"))
        ry += 32
    b.append(T(18, H - 16, "Vortex's names lean RISC-V/academic; NVIDIA/AMD/Intel/Apple ship the same structure under marketing names.", "s"))
    return svg(W, H, "GPU terminology across vendors", "\n".join(b))


# ----------------------------------------------------------------------------
# Ch.9 Fig 5 (bonus): MIPS vs RISC-V vs the field — comparison
# ----------------------------------------------------------------------------
def fig_mips_vs_riscv():
    W, H = 940, 300
    b = []
    b.append(T(18, 26, "MIPS vs RISC-V: a licensed 1980s RISC ISA vs an open 2010s standard", "t"))
    cols = ["", "MIPS (1985)", "RISC-V (2010)"]
    colx = [20, 300, 620]
    colw = [270, 310, 310]
    for k, c in enumerate(cols):
        b.append(R(colx[k], 50, colw[k] - 4, 30, "box", rx=6))
        b.append(T(colx[k] + colw[k] / 2, 70, c, "s", "middle", "600"))
    rows = [
        ("Ownership", "licensed ISA (MIPS Tech/SGI)", "open, royalty-free spec"),
        ("Origin", "Stanford (Hennessy/Patterson)", "UC Berkeley (Asanović/Patterson)"),
        ("Registers", "32 GPRs, $0 = zero", "32 x-regs, x0 = zero"),
        ("Instruction formats", "R / I / J", "R / I / S / B / U / J"),
        ("Branches", "branch delay slot", "PC-relative, no delay slot"),
        ("Endianness", "bi-endian (configurable)", "fixed per config, extensible"),
        ("Extensions", "fixed + vendor MIPS*", "modular M/A/F/D/C/V/B..."),
        ("Fell to", "ARM/x86 in phones/servers", "rising in MCU→server→AI"),
    ]
    ry = 88
    for r, row in enumerate(rows):
        b.append(R(colx[0], ry, colw[0] - 4, 26, "grey", rx=4))
        b.append(T(colx[0] + 10, ry + 17, row[0], "s", "start", "600"))
        for k in (1, 2):
            b.append(R(colx[k], ry, colw[k] - 4, 26, "box" if k == 1 else "acc", rx=4))
            b.append(T(colx[k] + colw[k] / 2, ry + 17, row[k], "s", "middle"))
        ry += 30
    b.append(T(18, H - 16, "Both are load-store RISC with ~32 registers; RISC-V keeps the discipline and adds modularity + openness.", "s"))
    return svg(W, H, "MIPS vs RISC-V comparison", "\n".join(b))


if __name__ == "__main__":
    os.makedirs(OUT, exist_ok=True)
    write("fig-mips-riscv-pipeline.svg", fig_pipeline())
    write("fig-mips-riscv-formats.svg", fig_formats())
    write("fig-riscv-modular.svg", fig_riscv_modules())
    write("fig-cpu-datapath.svg", fig_datapath())
    write("fig-vortex-system.svg", fig_vortex_system())
    write("fig-vortex-simt.svg", fig_vortex_simt())
    write("fig-vortex-memory.svg", fig_vortex_memory())
    write("fig-gpu-terminology.svg", fig_terminology())
    write("fig-mips-vs-riscv.svg", fig_mips_vs_riscv())
    print("done:", 9, "figures")
