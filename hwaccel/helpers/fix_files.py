#!/usr/bin/env python3
"""Re-derive findings.file for rows that point at documentation/build glue instead of code.

`git show --name-only` lists paths alphabetically, so the naive "first changed file" often lands on
a README, CHANGELOG, CMakeLists or docs page. This repairs exactly those rows: for every finding
whose recorded file is not a source file, it re-picks the most representative source file from the
commit, preferring paths that match the finding's backend. Rows that already name a source file are
left untouched (re-ranking them globally tends to pick worse files).

Usage:  python3 fix_files.py [--dry]
"""
import os
import re
import sqlite3
import subprocess
import sys

BASE = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
DB = os.path.join(BASE, "findings.db")

CODE_EXT = (".cu", ".cuh", ".hip", ".cpp", ".cc", ".cxx", ".c", ".hpp", ".hh", ".h", ".py",
            ".rs", ".metal", ".comp", ".glsl", ".cl", ".wgsl", ".mm", ".m", ".go", ".java",
            ".swift", ".s", ".S", ".loom", ".mlir", ".td", ".idl")
DOC_EXT = (".md", ".rst", ".txt", ".asciidoc", ".adoc", ".tex", ".html", ".pdf", ".json",
           ".yaml", ".yml", ".cfg", ".ini", ".toml")
DOCNAME = re.compile(r"(^|/)(README|CHANGELOG|LICENSE|NOTICE|AUTHORS|CONTRIBUTING|SECURITY|"
                     r"CODE_OF_CONDUCT|RELEASE|TODO|FAQ)([.-][a-z0-9]+)?$", re.I)
BUILD = re.compile(r"(CMakeLists\.txt$|\.cmake$|BUILD(\.bazel)?$|WORKSPACE$|Makefile$|\.mk$|"
                   r"\.bazelrc$|setup\.(py|cfg)$|pyproject\.toml$|Cargo\.lock$|\.bzl$)", re.I)
DOC_DIR = re.compile(r"(^|/)(docs?|media|website|blog|notes|g3doc|man)(/|$)", re.I)
TEST_DIR = re.compile(r"(^|/)(tests?|testing|test-e2e|unittests?|e2e)(/|$)|_test\.(py|cc|cpp|go)$|"
                      r"Test\.(cpp|h|py)$", re.I)

# backend -> regex of path fragments that own that backend's code
PREF = {
    "cuda": r"cuda|\.cu(h)?$|nvrtc|ptx|cublas|cudnn|nccl|cute|cutlass|tcgen|tma|nvshmem|flash",
    "rocm": r"rocm|hip|gfx|mi[0-9]{3}|cdna|rdna|composable|aiter|mori|\.hip$|mfma|wmma|rocshmem",
    "sycl": r"sycl|dpct|_xe|xe_|xe\.|spir|level.?zero|l0|libsycl",
    "oneapi": r"oneapi|oneccl|onednn|dpcpp|sycl|libsycl",
    "ipex": r"ipex|xpu|intel",
    "xpu": r"xpu|intel|sycl|onednn|level_zero",
    "amx": r"amx|joint_?matrix|vnni|ext_oneapi_matrix|mlir",
    "vulkan": r"vulkan|\.comp$|\.glsl$|vk|Vulkan",
    "opencl": r"opencl|\.cl$|cl_|OpenCL",
    "metal": r"metal|mps|\.metal$|apple|Air",
    "webgpu": r"webgpu|wgsl|dawn",
    "dml": r"directml|dml|dxcore|dxdispatch|d3d12|D3D12",
    "cpu": r"cpu|vec|simd|aarch|arm|neon|x86|amx|dnnl|onednn|xnnpack|kernels",
    "triton": r"triton|gluon|pallas",
    "tpu": r"tpu|pallas|mosaic",
    "npu": r"npu|ascend|cann|aclnn",
    "hpu": r"hpu|gaudi|habana",
    "neuron": r"neuron|trainium",
    "musa": r"musa|mudnn",
    "mlu": r"mlu|cambricon",
    "onnx": r"onnx|openvino",
    "openvino": r"openvino|nncf",
}


def is_source(path):
    base = path.rsplit("/", 1)[-1]
    if base.endswith(DOC_EXT) or DOCNAME.search(base) or BUILD.search(path):
        return False
    return base.endswith(CODE_EXT)


def is_doc_or_build(path):
    """A row needs repair when its file is docs/build glue, or a test-only file with no code."""
    base = path.rsplit("/", 1)[-1]
    return (not is_source(path)) or base == ".gitignore"


def rank(path, backend, deleted=False):
    """Return (tier, length, path) — lower is better."""
    pat = PREF.get(backend)
    code = is_source(path)
    if deleted:
        return (9, len(path), path)
    if code:
        if pat and re.search(pat, path, re.I):
            tier = 0
        elif DOC_DIR.search(path) or TEST_DIR.search(path):
            tier = 2
        else:
            tier = 1
    else:
        tier = 8
    return (tier, len(path), path)


def changed_files(proj, sha):
    """Files touched by the commit, split into (surviving, deleted)."""
    def run(args):
        r = subprocess.run(["git", "-C", os.path.join(BASE, "git-repos", proj)] + args,
                           capture_output=True, text=True, errors="replace")
        return r.stdout
    out = run(["show", "--name-status", "--diff-filter=ACMRT", "--format=", sha])
    keep = [l.split("\t")[-1].strip() for l in out.split("\n") if l.strip()]
    out = run(["show", "--name-status", "--diff-filter=D", "--format=", sha])
    gone = [l.split("\t")[-1].strip() for l in out.split("\n") if l.strip()]
    if not keep and not gone:  # merge commit (PR merge): diff against the first parent
        keep = [l.strip() for l in run(["diff-tree", "-r", "--name-only", "--no-commit-id",
                                       sha + "^", sha]).split("\n") if l.strip()]
    return keep, gone


def main(dry=False):
    c = sqlite3.connect(DB)
    rows = c.execute("select id, project, commit_id, backend, file from findings").fetchall()
    todo = [r for r in rows if is_doc_or_build(r[4])]
    print(f"rows needing repair: {len(todo)} of {len(rows)}")
    changed = still_doc = 0
    for rid, proj, sha, backend, cur in todo:
        keep, gone = changed_files(proj, sha)
        files = keep or gone
        if not files:
            continue
        best = sorted(files, key=lambda p: rank(p, backend))[0]
        if not is_source(best):
            still_doc += 1
        if best != cur:
            changed += 1
            if not dry:
                c.execute("update findings set file=? where id=?", (best, rid))
            if changed <= 10:
                print(f"  row {rid} [{backend}] {cur}  ->  {best}")
    if not dry:
        c.commit()
    left = c.execute("select count(*) from findings where file like '%.md' or file like '%.rst' "
                     "or file like '%CMakeLists.txt' or file like '%BUILD' or file like '%.txt' "
                     "or file like '%.asciidoc' or file = '.gitignore'").fetchone()[0]
    print(f"{'DRY ' if dry else ''}updated {changed} rows; rows still pointing at docs/build "
          f"(commit touched only docs): {left}")


if __name__ == "__main__":
    main("--dry" in sys.argv)
