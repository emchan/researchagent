#!/usr/bin/env python3
"""Regenerate docs/authors.md from findings.db (+ the cloned repos' commit metadata).

Author identity, e-mail and date come from the commits recorded in findings.db; affiliation is
inferred from the commit e-mail domain; per-project language mix is a file census of each repo
(`git ls-files`). Usage:  python3 helpers/make_authors.py
"""
import collections
import json
import os
import sqlite3
import subprocess

BASE = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
DB = os.path.join(BASE, "findings.db")
REPOS = os.path.join(BASE, "git-repos")
OUT = os.path.join(BASE, "docs", "authors.md")

ORG = {
    "intel.com": "Intel", "amd.com": "AMD", "nvidia.com": "NVIDIA", "google.com": "Google",
    "meta.com": "Meta", "deepseek.com": "DeepSeek", "microsoft.com": "Microsoft",
    "openai.com": "OpenAI", "huggingface.co": "Hugging Face", "qq.com": "Tencent",
    "outlook.com": "Microsoft (outlook)", "gmail.com": "independent/unspecified",
    "users.noreply.github.com": "GitHub (unspecified)", "together.ai": "Together AI",
    "mindcharger.com": "Mindcharger/Nebius", "redhat.com": "Red Hat",
    "163.com": "independent (163.com)", "danieldk.eu": "independent",
    "spoczynski.com": "independent", "protonmail.com": "independent",
    "pensando.io": "Pensando/AMD", "foxmail.com": "independent (foxmail)",
    "bluewin.ch": "independent", "serveurperso.com": "independent",
    "tensorflow.org": "TensorFlow (Google)", "andrew.cmu.edu": "CMU",
    "corp.netease.com": "NetEase", "msu.edu": "MSU", "uwaterloo.ca": "University of Waterloo",
}
GENERIC = {"independent/unspecified", "GitHub (unspecified)", "Microsoft (outlook)"}
EXT_LANG = {
    ".py": "Python", ".cpp": "C++", ".cc": "C++", ".hpp": "C++", ".cu": "CUDA", ".cuh": "CUDA",
    ".c": "C", ".rs": "Rust", ".go": "Go", ".js": "JS", ".ts": "TS", ".metal": "Metal (MSL)",
    ".glsl": "GLSL", ".comp": "GLSL", ".cl": "OpenCL C", ".wgsl": "WGSL", ".hip": "HIP/ROCm",
    ".mm": "Objective-C++", ".f90": "Fortran", ".java": "Java", ".swift": "Swift",
    ".proto": "Protobuf", ".bzl": "Starlark", ".S": "ASM", ".loom": "Loom (HRX)",
}


def dom(email):
    return email.split("@")[-1].lower() if "@" in email else "none"


def load_findings():
    c = sqlite3.connect(DB)
    rows = []
    for proj, sha in c.execute("select project, commit_id from findings order by id"):
        r = subprocess.run(
            ["git", "-C", os.path.join(REPOS, proj), "show", "-s",
             "--format=%an|%ae|%aI|%s", sha],
            capture_output=True, text=True)
        if r.returncode:
            raise SystemExit(f"commit {sha} not found in {proj}")
        an, ae, ai, msg = r.stdout.rstrip("\n").split("|", 3)
        backend = c.execute("select backend from findings where commit_id=?", (sha,)).fetchone()[0]
        rows.append({"proj": proj, "sha": sha, "author": an, "email": ae,
                    "date": ai[:10], "backend": backend, "msg": msg})
    return rows


def language_census(projects):
    out = {}
    for p in projects:
        files = subprocess.run(["git", "-C", os.path.join(REPOS, p), "ls-files"],
                               capture_output=True, text=True).stdout.split("\n")
        cnt = collections.Counter()
        for f in files:
            if "." not in f.rsplit("/", 1)[-1]:
                continue
            lang = EXT_LANG.get("." + f.rsplit(".", 1)[1].lower())
            if lang:
                cnt[lang] += 1
        out[p] = cnt
    return out


def build(rows):
    langs = language_census(sorted({r["proj"] for r in rows}))
    A = collections.defaultdict(lambda: {"n": 0, "projects": collections.Counter(),
                                         "backends": collections.Counter(),
                                         "domains": collections.Counter(),
                                         "dates": [], "emails": []})
    for r in rows:
        a = A[r["author"]]
        a["n"] += 1
        a["projects"][r["proj"]] += 1
        a["backends"][r["backend"]] += 1
        a["domains"][dom(r["email"])] += 1
        a["dates"].append(r["date"])
        a["emails"].append(r["email"])

    def affiliation(name):
        a = A[name]
        dm = a["domains"].most_common(1)[0][0]
        if dm in GENERIC or dm == "gmail.com":
            for e in a["emails"]:
                o = ORG.get(dom(e))
                if o and o not in GENERIC:
                    return o
        return ORG.get(dm, dm)

    n_authors = len(A)
    n_rows = len(rows)

    # --- top contributors -----------------------------------------------------
    t1 = ["| # | Author | Affiliation (from commit e-mail) | Projects (findings) | Backends |"
          " Findings | Active window |",
          "|--:|---|---|---|---|--:|---|"]
    for i, (name, a) in enumerate(sorted(A.items(), key=lambda kv: -kv[1]["n"])[:40], 1):
        pr = ", ".join(f"{p}×{n}" for p, n in a["projects"].most_common(4))
        bk = ", ".join(b for b, _ in a["backends"].most_common(4))
        t1.append(f"| {i} | {name} | {affiliation(name)} | {pr} | {bk} | {a['n']} | "
                  f"{min(a['dates'])} → {max(a['dates'])} |")

    # --- affiliation rollup --------------------------------------------------
    D = collections.Counter()
    DA = collections.defaultdict(set)
    DP = collections.defaultdict(collections.Counter)
    DBk = collections.defaultdict(collections.Counter)
    for r in rows:
        o = affiliation(r["author"])
        D[o] += 1
        DA[o].add(r["author"])
        DP[o][r["proj"]] += 1
        DBk[o][r["backend"]] += 1
    t2 = ["| Affiliation | Findings | Distinct authors | Main projects | Main backends |",
          "|--|--:|--:|---|---|"]
    for o, n in D.most_common(18):
        t2.append(f"| {o} | {n} | {len(DA[o])} | "
                  + ", ".join(p for p, _ in DP[o].most_common(4)) + " | "
                  + ", ".join(b for b, _ in DBk[o].most_common(4)) + " |")

    # --- cross-project contributors -----------------------------------------
    multi = [(k, v) for k, v in A.items() if len(v["projects"]) >= 2]
    multi.sort(key=lambda kv: (-len(kv[1]["projects"]), -kv[1]["n"]))
    t3 = ["| Author | Findings | Projects | Backends | Contact domain |", "|---|--:|---|---|---|"]
    for name, a in multi[:12]:
        pr = ", ".join(f"{p} ({n})" for p, n in a["projects"].most_common())
        bk = ", ".join(b for b, _ in a["backends"].most_common(4))
        email = collections.Counter(a["emails"]).most_common(1)[0][0]
        t3.append(f"| {name} | {a['n']} | {pr} | {bk} | `{email.split('@')[-1]}` |")

    # --- per-project leads ---------------------------------------------------
    P = collections.defaultdict(lambda: collections.defaultdict(collections.Counter))
    PRJ = collections.defaultdict(list)
    for r in rows:
        P[r["proj"]][r["author"]][r["email"]] += 1
        PRJ[r["proj"]].append(r)
    t4 = ["| Project | Findings | Lead authors (count) | Dominant affiliations |"
          " Primary languages |", "|--|--:|---|---|---|"]
    for proj in sorted(PRJ, key=lambda p: -len(PRJ[p])):
        leads = sorted(P[proj].items(), key=lambda kv: -sum(kv[1].values()))[:3]
        lead = ", ".join(f"{n} ({sum(e.values())})" for n, e in leads)
        affs = collections.Counter(affiliation(r["author"]) for r in PRJ[proj])
        lk = ", ".join(k for k, _ in langs[proj].most_common(4))
        t4.append(f"| {proj} | {len(PRJ[proj])} | {lead} | "
                  + ", ".join(f"{a}×{n}" for a, n in affs.most_common(3)) + f" | {lk} |")

    bots = collections.Counter(r["author"] for r in rows
                               if "bot" in r["author"].lower()
                               or r["author"] in ("jax authors", "A. Unique TensorFlower",
                                                  "PyTorch MergeBot", "sglang-bot",
                                                  "metamergebot", "LightSeek Foundation"))
    dates = sorted(r["date"] for r in rows)
    back = collections.Counter(r["backend"] for r in rows)
    noncuda = sum(n for b, n in back.items() if b != "cuda")

    return f"""# Authors of Non-CUDA / CUDA-Backend Work

This document records the people behind the {n_rows} findings in `findings.db`: who they are,
which projects they touched, their (inferred) affiliation, the languages each project is written
in, and what they are notable for. Commit dates span {dates[0]} → {dates[-1]}; {noncuda} of the
{n_rows} findings concern non-CUDA backends and {back['cuda']} concern CUDA features/bugs.

**Method / caveats**
- Author name, e-mail and date were read from the commits recorded in `findings.db`
  (`git show -s --format=%an|%ae|%aI <commit_id>`), so every row is tied to a real commit hash.
- **Affiliation is inferred from the commit e-mail domain.** Contributors using
  `users.noreply.github.com` or a personal domain are listed as unaffiliated unless another of
  their findings used a corporate address. Real employers may differ.
- Mirror/automation identities appear in these histories and are *not* independent people:
  {", ".join(f"`{b}` ({n})" for b, n in bots.most_common())}.
- Languages are a file census of each repository (`git ls-files` extension counts), not of the
  individual's own code.
- {n_authors} distinct author identities contributed the {n_rows} findings; only {len(multi)} span
  ≥2 projects, which shows backend work is organised per-vendor rather than per-person.

Regenerate with `python3 helpers/make_authors.py`.

## Affiliation rollup

{os.linesep.join(t2)}

## Top contributors

{os.linesep.join(t1)}

## Cross-project contributors

{os.linesep.join(t3)}

## Per-project leads and languages

{os.linesep.join(t4)}

## Notable individuals and what they did

- **Stuart Sul** (ThunderKittens) — owns the tile-primitive layer: SM120 support (`d60dc325`),
  ARM-CPU compatibility (`02e9acbd`), pinned host memory (`41f4c2a7`), TMA descriptor prefetch
  (`7c60e091`), cluster sync primitives (`82628bee`), NVRTC/CUDA-13 fixes (`0230013a`).
- **Keren Zhou** (Triton) — Proton profiler + CUDA-graph tracing work: multi-stream AMD graph test
  (`c57bf6d2c`), GC-during-capture fix (`758c62f22`), vLLM-compatible graph tracing for expert
  parallelism (`3c2e6f87d`).
- **Qianfeng Zhang** (AMD, xFormers) — maintains the AMD memory-efficient attention kernels
  upstreamed into xFormers (`9a2cd3ef` prefetch pipeline, `836cd905`, `baf5eb1f`, `528e5ae2`).
- **Venus-Tzz** (Ascend, DeepSpeed) — the Huawei NPU kernel line: graph ops (`478228b64`), CANN
  pinned-host registration (`0ca14e831`), FusedLion/LAMB/Quantizer (`2b14a066b`), RoPE/KV-cache
  correctness (`a7c01f574`), LAMB + int4/int8 dequant fix (`f7a717775`).
- **Mohit Sharma** (ROCm, TGI) — ported FP8 KV cache, Marlin/MoE kernels and flash-decoding to
  ROCm (`c20025db`, `e07acc7f`, `880ab9c2`, `8f66d323`, `c07a2cc8`).
- **Justin Stoecker** (Microsoft, DirectML) — DML graph compilation/device work (`61a1a5085`
  CompileGraph, `32e3d1295` serialized graphs) and quantized conv ops (`d1bb24b31`, `4d65cad0b`).
- **Wang, Yi** (Intel) — the most cross-cutting contributor: XPU/oneAPI/IPEX work across TGI
  (`6a2fa835` XCCL, `f6005d68` XPU LoRA, `6685e8fc` oneAPI image), Diffusers (`1e004eb6e`,
  `bb56997d4`) and Transformers (`7db0255f5`).
- **llama.cpp's backend spread** — Jeff Bolz (NVIDIA, Vulkan: `779b413a6` FP8/scaled matmul),
  Pascal (independent, CUDA/Metal/ROCm), cwriter (SYCL), Xuan-Son Nguyen (Hugging Face, WebGPU),
  each carrying a different backend's findings.
- **Artur Gainullin / Krzysztof Filipek** (Intel, sycl-compiler) — SYCL graph record-replay
  (`51b7323ddc`, `74eda9c0f2`); **Dounia Khaldi** (Intel) — AMX/Joint-Matrix (`93d48619f1`,
  `c3c5d6383b`); **taozha2 / Jiexin-Zheng / Luo Yu** (Intel) and **Marcin Spoczynski**
  (independent) — the sycl-tla BMG GEMM regression, Xe load fixes and FMHA LSE output.
- **Shangyan Zhou** and **Chenggang Zhao** (DeepSeek) — the expert-parallel line across DeepEP and
  DeepGEMM: cuMem cross-process sharing (`9249c25`), graph-safe dispatch (`92fe2de`, `a8299ca`),
  Mega-MoE/FP4 indexer (`7f2a703`), replay-safe split barriers (`5081f85`).
- **Diego Caballero** (NVIDIA, cuda-tile) — owns the CUDA Tile IR release/LLVM-sync cadence.
- **Nikita Shulga** (PyTorch) — Metal SDPA exposure (`83e3e8add0d`), AArch64 oneDNN default
  (`c38c89461d5`), macOS wheel/oneDNN build changes (`d5e5e58e1ef`, `1868c33e439`).
- **Bin Bao** (Meta, PyTorch) — the AOTInductor CUDA-graph runtime (`84d2ed18688`, `53b8994d96a`,
  `e361c411356`).
- **Saeed Maleki** (Microsoft, MSCCL) — the custom-collective runtime: LL/LL128 and 2-D
  hierarchical AllToAll (`e74fa51`, `10d847e`), runtime algorithm selection (`0e490fc`),
  scratch-pad preallocation (`84856d9`) and the half-precision/clipping fixes (`baa3a6e`,
  `b8d148f`); Yifan Xiong added the 2-D AllToAll and CUDA 11.6 device-link fix (`80ce192`).
- **Jordan Juravsky / Benjamin Spector** (Mindcharger-Nebius / Stanford) — the
  persistent-megakernel line built on ThunderKittens (`f1983a8`, `d94e12c`).

## Reading the affiliation signal

- **Intel** dominates the SYCL/XPU evidence base — `sycl-tla`, `sycl-compiler`, and the
  XPU/IPEX/oneAPI work inside `pytorch`, `vllm`, `sglang`, `tgi`, `transformers`, `diffusers`.
- **AMD** dominates ROCm — all of `rccl`, plus AMD kernel/CI work in `sglang`, `pytorch`, `vllm`,
  `jax`, `transformers`, `diffusers`, `xformers`, `flash-attention`.
- **NVIDIA** authors cluster in the CUDA-feature findings (`nccl`, `cutlass`, `cuda-tile`,
  `flash-attention` CuTe kernels) — the "CUDA features" category of the task.
- **DeepSeek** and **Tencent** (`qq.com`) supply the MoE/expert-parallel and SageAttention kernels.
- **Google** authors cluster on TPU/XLA and Triton-codegen findings (`jax`, `tensorflow`).
- Vendor-neutral contributors (GitHub-noreply / personal domains) carry a large share of the
  serving-stack backends (`vllm`, `sglang`, `xformers`, `diffusers`), which is where community
  AMD/Ascend/NVIDIA ports land.
"""


if __name__ == "__main__":
    # Build content BEFORE opening the output file: load_findings() raises
    # SystemExit when a findings.db commit is missing from the clone set, and
    # open(OUT, "w") would otherwise truncate the previous good output first.
    content = build(load_findings())
    with open(OUT, "w") as f:
        f.write(content)
    print("wrote", OUT)
