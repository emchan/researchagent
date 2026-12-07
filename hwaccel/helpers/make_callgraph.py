#!/usr/bin/env python3
"""Static call-graph analysis of device-capability functions (README step 9).

No ctags/cscope/clang is installed in this environment, so the analyzer uses two static
front-ends:
  * Python  -- the standard-library `ast` module: resolves function defs and all call sites,
               keeping the enclosing function so the edge is caller -> callee.
  * C/C++   -- an index built with `git grep -n` over the tracked tree, then a regex for
               out-of-line definitions (`ret type \n name(...) {`) and call sites.

Scope: the repos and files most relevant to hardware capability checks. The result is
docs/callgraph.md with per-function tables, Mermaid graphs and a methodology/caveats section.
Usage:  python3 make_callgraph.py
"""
import ast
import collections
import os
import re
import subprocess

BASE = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
REPOS = os.path.join(BASE, "git-repos")
OUT = os.path.join(BASE, "docs", "callgraph.md")

PY_REPOS = ["vllm", "sglang", "pytorch", "triton", "jax", "transformers", "diffusers", "deepspeed"]
CPP_REPOS = ["llama-cpp", "pytorch", "directml", "sycl-compiler", "nccl", "rccl", "msccl"]

CAP_RE = re.compile(
    r"(device_capab|device_propert|is_.*available|is_.*supported|supports_op|supports_buft|"
    r"get_device_name|get_device_count|get_current_device|device_name|is_.*gpu|"
    r"arch|capabilit|is_pin_memory|is_fully_connected|is_integrated_gpu|amx|sm90|sm100|gfx9)",
    re.I,
)
# Focus the analyzer on capability *entry points* rather than every helper that mentions arch.
ENTRY_RE = re.compile(
    r"^(get_device_capability|get_device_properties|get_device_name|get_device_count|"
    r"get_current_device|is_pin_memory_available|is_fully_connected|is_integrated_gpu|"
    r"get_device_communicator_cls|device_capability|device_compute_capability|"
    r"supports_op|device_supports_op|supports_buft|backend_init|device_init|"
    r"get_device_capabilities|_init_amx_conv_state|amx_process_weight_after_loading)$",
    re.I,
)
# Source-only paths: tests/CI/examples are not production call sites.
SKIP_DIR = re.compile(r"(^|/)(test|tests|test-e2e|unittests|ci|\.ci|examples?|benchmarks?|"
                      r"scripts|docs|tools|third_party/test)(/|$)", re.I)


def git_files(repo, pattern=None):
    cmd = ["git", "-C", os.path.join(REPOS, repo), "ls-files"]
    if pattern:
        cmd.append(pattern)
    return [os.path.join(REPOS, repo, f) for f in
            subprocess.run(cmd, capture_output=True, text=True).stdout.split("\n") if f]


def git_grep(repo, regex, pathspecs=None, limit=600):
    cmd = ["git", "-C", os.path.join(REPOS, repo), "grep", "-n", "-E", regex, "--"]
    cmd += pathspecs or []
    r = subprocess.run(cmd, capture_output=True, text=True, errors="replace")
    out = []
    for ln in r.stdout.split("\n")[:limit]:
        if not ln.strip() or ":" not in ln:
            continue
        path, rest = ln.split(":", 1)
        if ":" in rest:
            lineno, text = rest.split(":", 1)
        else:
            lineno, text = "0", rest
        out.append((path, lineno, text.strip()[:160]))
    return out


def py_analyze(repo):
    """Return { (qualname, file, line): [caller qualnames with file:line] }."""
    candidates = []
    for path in git_files(repo, "*.py"):
        relp = os.path.relpath(path, os.path.join(REPOS, repo))
        if SKIP_DIR.search(relp):
            continue
        try:
            text = open(path, errors="replace").read()
        except OSError:
            continue
        if not CAP_RE.search(text):
            continue
        candidates.append((path, text))
    defs = {}       # bare name -> list of (qualname, file, line)
    calls = []      # (caller qualname, file, line, callee name)
    for path, text in candidates:
        try:
            tree = ast.parse(text)
        except (SyntaxError, ValueError):
            continue
        rel = os.path.relpath(path, REPOS)
        # index every def with its qualified (class.method) name and line
        for node in ast.walk(tree):
            if isinstance(node, (ast.FunctionDef, ast.AsyncFunctionDef)) and ENTRY_RE.match(node.name):
                defs.setdefault(node.name, []).append((node.name, rel, node.lineno))
        # walk with a stack of enclosing definitions so each call gets a caller
        class V(ast.NodeVisitor):
            def __init__(self):
                self.stack = []
            def visit_FunctionDef(self, node):
                self.stack.append(node.name)
                self.generic_visit(node)
                self.stack.pop()
            visit_AsyncFunctionDef = visit_FunctionDef
            def visit_Call(self, node):
                name = None
                if isinstance(node.func, ast.Name):
                    name = node.func.id
                elif isinstance(node.func, ast.Attribute):
                    name = node.func.attr
                if name:
                    calls.append((".".join(self.stack) or "<module>", rel, node.lineno, name))
                self.generic_visit(node)
        V().visit(tree)
    callers = collections.defaultdict(list)
    for caller, f, line, callee in calls:
        if callee not in defs or not ENTRY_RE.match(callee) or SKIP_DIR.search(f):
            continue
        # Same-named capability methods exist on several backend classes. Group callers by
        # method name (the doc notes this ambiguity) and de-duplicate at render time.
        for dq, df, dl in defs[callee]:
            callers[(dq, df, dl)].append((caller, f, line))
    return callers


def cpp_analyze(repo, dirs):
    """Return rows (callee, callee_file, callee_line, caller, caller_file, caller_line)."""
    rows = []
    pats = [
        r"ggml_backend_[a-z0-9_]+_supports_op",
        r"ggml_backend_dev_supports_op",
        r"ggml_backend_supports_buft",
        r"ggml_backend_[a-z0-9_]+_init",
        r"ggml_backend_dev_init",
        r"urDeviceGetInfo",
        r"hipDeviceGetAttribute",
        r"cudaDeviceGetAttribute",
        r"at::cuda::getCurrentCUDAStream",
        r"getCurrentCUDAStream",
        r"(?:::)?CompileGraph",
        r"D3D12GetInterface",
    ]
    names = [p.replace("(?:::)?", "") for p in pats]
    for name in names:
        if name.startswith("at::") or "::" in name:
            hits = git_grep(repo, name.replace("::", "::"), dirs, limit=12)
        else:
            hits = git_grep(repo, r"\b" + re.escape(name) + r"\b", dirs, limit=12)
        if not hits:
            continue
        # first hit whose line looks like a definition, else the first hit
        defn = next((h for h in hits if re.search(r"\b" + re.escape(name) + r"\s*\(", h[2])
                     and ("(" in h[2]) and not h[2].lstrip().startswith("*")), hits[0])
        callers = [h for h in hits if h != defn and not h[2].lstrip().startswith(("*", "//", "#"))]
        for c in callers[:4]:
            rows.append((name, defn[0], defn[1], c[2][:80], c[0], c[1]))
    return rows


def backend_of(path):
    p = path.lower()
    for k, b in [("hip", "rocm"), ("rocm", "rocm"), ("vulkan", "vulkan"), ("metal", "metal"),
                 ("mps", "metal"), ("sycl", "sycl"), ("xpu", "xpu"), ("intel", "xpu"),
                 ("cuda", "cuda"), ("cpu", "cpu"), ("amx", "amx"), ("npu", "npu"),
                 ("tpu", "tpu"), ("opencl", "opencl"), ("directml", "dml"), ("dml", "dml")]:
        if k in p:
            return b
    return "shared"


def main():
    py = {}
    for repo in PY_REPOS:
        d = py_analyze(repo)
        for k, v in d.items():
            py[(repo,) + k] = v
        print(f"Python AST: {repo}: {len(d)} capability functions")
    cpp = {}
    scope = {
        "llama-cpp": ["ggml/src", "ggml/include", "src"],
        "pytorch": ["aten/src/ATen/native/cuda", "aten/src/ATen/native/hip",
                    "aten/src/ATen/native/mps", "aten/src/ATen/native/vulkan",
                    "aten/src/ATen/cuda", "c10/cuda"],
        "directml": ["DxDispatch/src", "Python/src", "Libraries"],
        "sycl-compiler": ["sycl/source", "unified-runtime/source"],
        "nccl": ["src"], "rccl": ["src"],
    }
    for repo in CPP_REPOS:
        cpp[repo] = cpp_analyze(repo, scope.get(repo))
        print(f"C/C++ index: {repo}: {len(cpp[repo])} capability edges")

    lines = [
        "# Device-Capability Functions and Call Graphs",
        "",
        "Static analysis of the functions that query / implement device capability and of the",
        "functions that call into them. Generated by `python3 helpers/make_callgraph.py` — all file:line",
        "references below were extracted from the checked-out sources, not hand-written.",
        "",
        "## Method and tooling",
        "",
        "`ctags`, `cscope` and `clang` are not installed in this environment, so the analyzer uses",
        "two static front-ends:",
        "",
        "1. **Python — `ast` (stdlib).** Parse each tracked `*.py` file that mentions a capability",
        "   keyword; index every `FunctionDef`/`AsyncFunctionDef`; record every `Call` together with",
        "   its enclosing function, giving caller→callee edges. Cannot resolve dynamic dispatch or",
        "   decorators that wrap a function at runtime.",
        "2. **C/C++ — `git grep` index + regex.** Search the tracked tree for capability API names",
        "   (`ggml_backend_dev_supports_op`, `urDeviceGetInfo`, `cudaDeviceGetAttribute`,",
        "   `hipDeviceGetAttribute`, `CompileGraph`, …), take the definition site and the call",
        "   sites from the indexed lines. Macro-generated definitions and aliases can be missed.",
        "",
        "Both are *static* approximations: virtual/dynamic calls are not resolved. Same-named",
        "capability methods on different backend classes (e.g. vLLM's `Platform` subclasses) are",
        "grouped by method name in the tables, so a caller edge means 'calls a method with this",
        "name', not a proven dynamic dispatch to a specific class.",
        "",
        "## Summary",
        "",
        "| Front-end | Repos scanned | Capability functions / APIs | Caller edges |",
        "|---|---|--:|--:|",
        f"| Python `ast` | {len(PY_REPOS)} | {len(py)} | {sum(len(v) for v in py.values())} |",
        f"| C/C++ grep+regex | {len(CPP_REPOS)} | {len({r[0] for v in cpp.values() for r in v})} | {sum(len(v) for v in cpp.values())} |",
        "",
    ]

    lines.append("## Key functions and their callers (Python, `ast`)\n")
    lines.append("| Repo | Callee (file:line) | Backend | Callers (enclosing function @ file:line) |")
    lines.append("|---|---|---|---|")
    shown = 0
    for (repo, qual, f, ln), callers in sorted(py.items(), key=lambda kv: (-len(kv[1]), kv[0])):
        if not callers or shown >= 45:
            continue
        uniq = list(dict.fromkeys(callers))
        cs = "; ".join(f"`{c[0]}` @ {c[1]}:{c[2]}" for c in uniq[:4])
        lines.append(f"| {repo} | `{qual}` @ {f}:{ln} | `{backend_of(f)}` | {cs} |")
        shown += 1
    lines.append("")

    lines.append("## Device-capability APIs and call sites (C/C++, static index)\n")
    lines.append("| Repo | API | Definition (file:line) | Caller line | Caller file:line |")
    lines.append("|---|---|---|---|---|")
    for repo, rows in cpp.items():
        for name, df, dl, call, cf, cl in rows[:14]:
            lines.append(f"| {repo} | `{name}` | {df}:{dl} | `{call}` | {cf}:{cl} |")
    lines.append("")

    lines.append("## Mermaid call graph — Python capability entry points\n")
    lines.append("```mermaid")
    lines.append("graph LR")
    n = 0
    for (repo, qual, f, ln), callers in sorted(py.items(), key=lambda kv: -len(kv[1])):
        if not callers or n >= 18:
            break
        callee_id = f"c{n}"
        lines.append(f'  {callee_id}["{qual}()\\n{repo} · {backend_of(f)}"]')
        for j, c in enumerate(callers[:3]):
            caller_id = f"p{n}_{j}"
            lines.append(f'  {caller_id}["{c[0]}()"] --> {callee_id}')
        n += 1
    lines.append("```")
    lines.append("")

    lines.append("## What the call graph shows\n")
    lines.append("- **vLLM** centralises capability detection in `Platform` subclasses")
    lines.append("  (`vllm/platforms/cuda.py`, `cpu.py`, `rocm.py`, `xpu.py`, `tpu.py`):")
    lines.append("  `get_device_capability`, `get_device_name`, `is_pin_memory_available` and")
    lines.append("  `is_fully_connected` are called from model runners, KV-cache managers and")
    lines.append("  distributed setup, which is exactly where backend-specific code is selected.")
    lines.append("- **sglang** calls `amx_utils.py` helpers from model/quantization layers to")
    lines.append("  choose AMX kernels for Intel CPUs; **PyTorch** routes capability checks through")
    lines.append("  `torch.cuda` / `torch.xpu` device guards into ATen's per-device kernels.")
    lines.append("- **llama.cpp** implements capability as a backend *interface*: each `ggml-*`")
    lines.append("  backend supplies `supports_op` / `supports_buft` / `init` callbacks, and the")
    lines.append("  registry (`ggml-backend-reg.cpp`, `ggml-backend-meta.cpp`) calls them to select a")
    lines.append("  device for each tensor op — the clearest non-CUDA dispatch structure in the set.")
    lines.append("- **SYCL runtime / DirectML** expose capability through UR Level Zero device-info")
    lines.append("  queries and D3D12 device/feature interfaces respectively; see `docs/kernels.md`")
    lines.append("  for the corresponding kernels and `docs/findings.md` for the commit evidence.")
    lines.append("")
    lines.append("Regenerate: `python3 helpers/make_callgraph.py`. Related: [`findings.md`](findings.md),")
    lines.append("[`kernels.md`](kernels.md), [`dependencies.md`](dependencies.md),")
    lines.append("[`index.html`](../index.html) (interactive).")
    open(OUT, "w").write("\n".join(lines) + "\n")
    print("wrote", OUT, len(lines), "lines")


if __name__ == "__main__":
    main()
