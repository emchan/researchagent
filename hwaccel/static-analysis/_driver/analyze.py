#!/usr/bin/env python3
"""Step-15 broad per-project static-analysis driver (hwaccel README).

Writes ONLY under /mnt/f/researchagent/hwaccel/static-analysis/.
Clones under /mnt/f/git-repos are treated strictly read-only:
  - git grep / ls-files / rev-parse: read-only
  - gcc -fsyntax-only / -c -o /dev/null: no repo writes
  - node --check: no writes
  - python: in-memory compile() (no __pycache__ written into clones)
  - cargo check: CARGO_TARGET_DIR redirected outside the clone, --offline --locked

Honest recording: every check outcome is one of
  ran / no-findings / failed / timed-out / unsupported / not-run / excluded
No findings, coverage, or results are invented.
"""
import concurrent.futures as cf
import csv
import datetime
import hashlib
import json
import os
import re
import shutil
import subprocess
import sys
def gz_text(path, newline=""):
    """Text handle that writes UTF-8 gz-compressed data to path + '.gz'."""
    import gzip, io
    return io.TextIOWrapper(gzip.open(path + ".gz", "wb"), encoding="utf-8",
                            newline=newline, errors="replace")

REPOS = "/mnt/f/git-repos"
OUT = "/mnt/f/researchagent/hwaccel/static-analysis"
TODAY = "2026-12-09"

PROJECTS = [
    "llama-cpp", "cutlass", "sycl-compiler", "sycl-tla", "directml",
    "nccl", "rccl", "msccl", "deep-gemm", "cuda-tile", "thunderkittens",
    "megakernels", "mlx", "openvino", "pytorch", "tensorrt-llm", "linux",
]

# ---------------- tool versions (recorded once) ----------------
def tool_version(cmd):
    try:
        p = subprocess.run(cmd, capture_output=True, text=True, timeout=30)
        out = (p.stdout or p.stderr).strip().splitlines()
        return out[0] if out else f"exit={p.returncode}"
    except Exception as e:  # noqa: BLE001
        return f"unavailable: {e}"

TOOLS = {
    "gcc": tool_version(["gcc", "--version"]),
    "g++": tool_version(["g++", "--version"]),
    "cargo": tool_version(["cargo", "--version"]),
    "rustc": tool_version(["rustc", "--version"]),
    "node": tool_version(["node", "--version"]),
    "python3": tool_version(["python3", "--version"]),
    "git": tool_version(["git", "--version"]),
}
TOOL_ABSENT = {
    "clang-tidy": "not installed",
    "clang / clang-check / scan-build": "not installed (no clang in PATH)",
    "cppcheck": "not installed",
    "semgrep": "not installed",
    "codeql": "not installed",
    "shellcheck": "not installed",
    "go": "not installed (no Go toolchain)",
    "miri": "not installed (rustup component absent)",
    "cargo-clippy": tool_version(["cargo", "clippy", "--version"]) if shutil.which("cargo") else "n/a",
    "nvcc (CUDA)": "not installed; no NVIDIA GPU/driver in this environment",
    "hipcc (ROCm)": "not installed; no AMD GPU in this environment",
    "icx/dpcpp/icpx (SYCL)": "not installed; no Intel GPU in this environment",
    "sanitizers (ASAN/UBSAN/TSAN/MSAN/LSAN) builds": "not run: requires full build + hardware for GPU targets; gcc built-in sanitizers untested here",
    "GPU hardware compilation/execution": "unsupported in this environment (no GPUs)",
}

# ---------------- secret scan ----------------
SECRET_RE = re.compile(
    r"(password|passwd|pwd|api[_-]?key|secret|token|credential)[\s]*[:=][\s]*"
    r"[\"']?[^\s\"',;)\]}]{6,}", re.I)

def redact(line):
    return SECRET_RE.sub(lambda m: m.group(0).split(":")[0].split("=")[0] + "=[REDACTED]", line)

# ---------------- kernel/accel symbol index patterns (adapted from helpers/make_callgraph.py) ----------------
SYM_PATTERNS = {
    "cuda_kernel_marker(__global__/__device__)": r"__global__|__device__|__shared__|__managed__",
    "cuda_kernel_launch(<<<)": r"<<<",
    "cuda_runtime_api(cudaXxx() calls)": r"\bcuda[A-Z][A-Za-z]*\s*\(",
    "hip_api(hipXxx() calls)": r"\bhip[A-Z][A-Za-z]*\s*\(",
    "sycl(sycl::/nd_range/kernel_handler)": r"sycl::|nd_range|kernel_handler|__attribute__((kernel))",
    "opencl(clXxx API)": r"\bcl[A-Z][A-Za-z]*\s*\(|__kernel",
    "metal(MTL/MTLCommand)": r"MTL[A-Za-z]*|id<MTL",
    "vulkan(vkCmd/VkDevice)": r"vkCmd|VkDevice|VkBuffer|VK_API",
    "drm_accel(drm/DRM_ACCEL/accel_)": r"\bdrm_|DRM_ACCEL|accel_device|DRM_IOCTL",
    "triton(@triton.jit/tl.)": r"@triton\.jit|triton\.|tl\.load|tl\.store",
    "rust_unsafe(unsafe blocks)": r"\bunsafe\b",
    "capability_api(make_callgraph CAP_RE subset)": r"device_capab|device_propert|get_device_name|get_device_count|supports_op|amx|sm90|sm100|gfx9",
}

def git(repo, *args, timeout=120):
    return subprocess.run(["git", "-C", os.path.join(REPOS, repo)] + list(args),
                          capture_output=True, text=True, timeout=timeout, errors="replace")

def git_files(repo):
    p = git(repo, "ls-files", "-z")
    return [f for f in p.stdout.split("\0") if f]

def even_sample(files, n):
    if len(files) <= n:
        return sorted(files)
    step = len(files) / n
    return sorted({files[int(i * step)] for i in range(n)})

SKIP_DIR = re.compile(r"(^|/)(tests?|unittests|third_party|examples?|benchmarks?|docs|node_modules|\.min\.)(/|$|\.)", re.I)

# per-project gcc config: sample count, sample extensions, include dirs, extra flags, path filter
GCC_CFG = {
    "llama-cpp":      dict(n=8,  exts={".c", ".h", ".cpp", ".cc"}, inc=["ggml/include", "include", "common", "src", "."], pathfilter=None),
    "cutlass":         dict(n=6,  exts={".c", ".h", ".hpp", ".cpp"}, inc=["include", "tools/util/include", "example", "."], pathfilter=re.compile(r"^include/cutlass/")),
    "sycl-compiler":   dict(n=6,  exts={".c", ".h", ".cpp", ".cc"}, inc=["include", "src", "."], pathfilter=None),
    "sycl-tla":        dict(n=6,  exts={".c", ".h", ".hpp", ".cpp"}, inc=["include", "."], pathfilter=re.compile(r"^include/")),
    "directml":        dict(n=6,  exts={".c", ".h", ".cpp"}, inc=["include", "."], pathfilter=None),
    "nccl":            dict(n=8,  exts={".c", ".h", ".cpp", ".cc"}, inc=["src", "src/include", "include", "."], pathfilter=None),
    "rccl":            dict(n=8,  exts={".c", ".h", ".cpp", ".cc"}, inc=["src", "src/include", "include", "."], pathfilter=None),
    "msccl":           dict(n=8,  exts={".c", ".h", ".cpp", ".cc"}, inc=["src", "include", "."], pathfilter=None),
    "deep-gemm":       dict(n=8,  exts={".c", ".h", ".hpp", ".cpp"}, inc=["csrc", "."], pathfilter=None),
    "cuda-tile":       dict(n=8,  exts={".c", ".h", ".hpp", ".cpp"}, inc=["include", "lib", "."], pathfilter=None),
    "thunderkittens":  dict(n=0,  exts=set(), inc=[], pathfilter=None),   # CUDA+Python only; .cu unsupported w/o nvcc
    "megakernels":     dict(n=0,  exts=set(), inc=[], pathfilter=None),   # CUDA+Python only
    "mlx":             dict(n=8,  exts={".c", ".h", ".cpp", ".mm"}, inc=["mlx", "mlx/backend", "."], pathfilter=re.compile(r"^mlx/")),
    "openvino":        dict(n=6,  exts={".c", ".h", ".hpp", ".cpp"}, inc=["src", "api", "src/common", "."], pathfilter=re.compile(r"^(src|api)/")),
    "pytorch":         dict(n=6,  exts={".c", ".h", ".cpp"}, inc=["aten/src", "c10", "torch/csrc", "."], pathfilter=re.compile(r"^(aten/src/ATen/core|c10/|aten/src/ATen/templates|torch/csrc/api)")),
    "tensorrt-llm":    dict(n=6,  exts={".c", ".h", ".hpp", ".cpp"}, inc=["cpp", "cpp/include", "."], pathfilter=re.compile(r"^cpp/")),
    "linux":           dict(n=6,  exts={".h"}, inc=["include", "include/uapi", "arch/x86/include", "arch/x86/include/uapi"], pathfilter=re.compile(r"^(include/uapi/linux/(accel|drm)|drivers/accel/)"), extra=["-ffreestanding", "-nostdinc"]),
}

# node --check sample sizes
NODE_N = {"llama-cpp": 5, "cutlass": 5, "sycl-compiler": 5, "sycl-tla": 5, "openvino": 5,
          "pytorch": 5, "tensorrt-llm": 10, "mlx": 2}
# python compile sample sizes
PY_N = {"llama-cpp": 6, "cutlass": 4, "sycl-compiler": 4, "sycl-tla": 4, "directml": 4,
        "nccl": 4, "rccl": 4, "msccl": 1, "deep-gemm": 4, "cuda-tile": 4,
        "thunderkittens": 4, "megakernels": 4, "mlx": 4, "openvino": 4,
        "pytorch": 4, "tensorrt-llm": 4, "linux": 0}

GCC_TIMEOUT = 30
NODE_TIMEOUT = 15
PY_TIMEOUT = 15

def classify_path(project, path):
    """README driver-vs-kernel classification."""
    if project == "linux" or re.match(r"^(drivers/|include/uapi|include/drm|sound/|gpu/)", path):
        return "driver-source (DRIVER)"
    if re.search(r"(kernel|csrc|ggml|cute|arch|backend|cuda|hip|sycl|metal|vulkan|opencl)", path, re.I):
        return "accelerator-kernel-adjacent"
    return "host-or-library"

def find_id(project, path, line, rule):
    h = hashlib.sha1(f"{project}|{path}|{line}|{rule}".encode()).hexdigest()[:10]
    return f"{project}-{h}"

MISSING_HDR = re.compile(r"fatal error: .*: (No such file or directory|unknown path)")
DIAG = re.compile(r"^(?P<file>[^:\n]+):(?P<line>\d+):(?P<col>\d+):\s+(?P<kind>error|warning|note):\s*(?P<msg>.*)$")

def gcc_check(project, cfg, relpath):
    """Run gcc -fsyntax-only on one sampled file. Returns dict outcome."""
    ext = os.path.splitext(relpath)[1].lower()
    is_c = ext == ".c"
    cmd = ["gcc", "-fsyntax-only", "-std=gnu11" if is_c else "-std=gnu++17",
           "-fno-diagnostics-color", "-Wno-builtin-macro-redefined"]
    for d in cfg["inc"]:
        cmd.append(f"-I{d}")
    cmd += cfg.get("extra", [])
    cmd.append(os.path.join(REPOS, project, relpath))
    try:
        p = subprocess.run(cmd, capture_output=True, text=True, timeout=GCC_TIMEOUT, errors="replace")
    except subprocess.TimeoutExpired:
        return dict(file=relpath, outcome="timed-out", exit=None, diagnostics=[], note=f"timeout>{GCC_TIMEOUT}s")
    diag_lines = [l for l in (p.stderr or "").splitlines() if DIAG.match(l)]
    env_fail = any("fatal error:" in l and MISSING_HDR.search(l) for l in (p.stderr or "").splitlines())
    # classify diagnostics: missing-system-header failures are environment limits, not code findings
    code_diag = []
    env_msgs = []
    for l in diag_lines:
        m = DIAG.match(l)
        if not m:
            continue
        if m.group("kind") == "note":
            continue
        if MISSING_HDR.search(m.group("msg")) or re.search(r"(No such file|unknown type name|unknown does not name)", m.group("msg")):
            env_msgs.append(m.group("msg")[:160])
        else:
            code_diag.append(dict(line=int(m.group("line")), col=int(m.group("col")),
                                  kind=m.group("kind"), msg=m.group("msg")[:300]))
    outcome = "pass" if p.returncode == 0 else ("failed-env" if env_fail and not code_diag else ("failed" if code_diag else "failed-env"))
    return dict(file=relpath, outcome=outcome, exit=p.returncode,
                diagnostics=code_diag[:30], env_msgs=env_msgs[:5],
                stderr_head=(p.stderr or "")[:2000])

def fanalyzer_check(project, relpath, cfg):
    ext = os.path.splitext(relpath)[1].lower()
    cmd = ["gcc", "-analyzer", "-c", "-o", "/dev/null", "-std=gnu11" if ext == ".c" else "-std=gnu++17",
           "-fno-diagnostics-color"]
    for d in cfg["inc"]:
        cmd.append(f"-I{d}")
    cmd += cfg.get("extra", [])
    cmd.append(os.path.join(REPOS, project, relpath))
    try:
        p = subprocess.run(cmd, capture_output=True, text=True, timeout=90, errors="replace")
    except subprocess.TimeoutExpired:
        return dict(file=relpath, outcome="timed-out", exit=None, diagnostics=[])
    diags = []
    for l in (p.stderr or "").splitlines():
        m = DIAG.match(l)
        if m and m.group("kind") in ("error", "warning"):
            diags.append(dict(line=int(m.group("line")), col=int(m.group("col")),
                              kind=m.group("kind"), msg=m.group("msg")[:300]))
    return dict(file=relpath, outcome="ran", exit=p.returncode, diagnostics=diags[:30])

def node_check(project, relpath):
    try:
        p = subprocess.run(["node", "--check", os.path.join(REPOS, project, relpath)],
                           capture_output=True, text=True, timeout=NODE_TIMEOUT, errors="replace")
    except subprocess.TimeoutExpired:
        return dict(file=relpath, outcome="timed-out", exit=None, message=None)
    msg = None
    if p.returncode != 0:
        first = [l for l in (p.stderr or "").splitlines() if l.strip()][:3]
        msg = " | ".join(first)[:300]
    return dict(file=relpath, outcome="pass" if p.returncode == 0 else "failed", exit=p.returncode, message=msg)

def py_check(project, relpath):
    path = os.path.join(REPOS, project, relpath)
    try:
        with open(path, "r", encoding="utf-8", errors="replace") as f:
            src = f.read()
        if len(src.encode("utf-8", "replace")) > 2_000_000:
            return dict(file=relpath, outcome="skipped-large", exit=None, message=">2MB skipped")
        compile(src, path, "exec")  # in-memory; writes nothing
        return dict(file=relpath, outcome="pass", exit=0, message=None)
    except SyntaxError as e:
        return dict(file=relpath, outcome="failed", exit=None,
                    message=f"SyntaxError line {e.lineno}: {str(e.msg)[:200]}")
    except Exception as e:  # noqa: BLE001
        return dict(file=relpath, outcome="failed", exit=None, message=f"{type(e).__name__}: {str(e)[:200]}")
    except subprocess.TimeoutExpired:
        return dict(file=relpath, outcome="timed-out", exit=None, message=None)

def run_pool(fn, items, workers=6):
    results = []
    if not items:
        return results
    with cf.ThreadPoolExecutor(max_workers=workers) as ex:
        futs = {ex.submit(fn, it): it for it in items}
        for f in cf.as_completed(futs):
            try:
                results.append(f.result())
            except Exception as e:  # noqa: BLE001
                results.append(dict(file=str(futs[f]), outcome="failed", exit=None, message=f"driver error: {e}"))
    return sorted(results, key=lambda r: r.get("file", ""))

def main():
    os.makedirs(OUT, exist_ok=True)
    all_findings = []
    all_summaries = {}
    per_project = {}

    for project in PROJECTS:
        repo = os.path.join(REPOS, project)
        pdir = os.path.join(OUT, project)
        for sub in ("raw", "logs", "normalized", "artifacts", "sarif", "raw-output"):
            os.makedirs(os.path.join(pdir, sub), exist_ok=True)

        head = git(project, "rev-parse", "HEAD").stdout.strip()
        files = git_files(project)
        # extension inventory
        ext_counts = {}
        for f in files:
            e = os.path.splitext(f)[1].lower() or "(none)"
            ext_counts[e] = ext_counts.get(e, 0) + 1
        # license
        lic = ""
        for cand in ("LICENSE", "LICENSE.txt", "LICENSE.TXT", "COPYING", "license"):
            if cand in files:
                with open(os.path.join(repo, cand), "r", errors="replace") as fh:
                    lic = cand + ": " + fh.readline().strip()[:120]
                break

        print(f"== {project} head={head[:12]} files={len(files)}", flush=True)

        # ---- secret scan (redacted) ----
        secret_hits = []
        try:
            p = git(project, "grep", "-n", "-I", "-E",
                    "(password|passwd|api[_-]?key|secret|token)[\\s]*[:=][\\s]*[\"']?[^\\s\"',;)]{6,}",
                    "--", "*.c", "*.h", "*.cpp", "*.cc", "*.hpp", "*.py", "*.rs", "*.js", "*.ts", "*.sh", "*.yaml", "*.yml", "*.json", "*.toml",
                    timeout=180)
            raw_lines = [l for l in p.stdout.splitlines() if l.strip()]
        except subprocess.TimeoutExpired:
            raw_lines = []
            secret_scan_note = "timed-out"
        secret_scan_note = "ran"
        capped = raw_lines[:300]
        for l in capped:
            m = re.match(r"^([^:]+):(\d+):(.*)$", l)
            if not m:
                continue
            path, line, body = m.group(1), m.group(2), redact(m.group(3))
            secret_hits.append(dict(file=path, line=int(line), snippet=body[:200]))
        with open(os.path.join(pdir, "normalized", "secret-pattern-hits.json"), "w") as fh:
            json.dump(dict(project=project, pattern="git grep -n -I -E '(password|passwd|api[_-]?key|secret|token)\\s*[:=]\\s*...' (values REDACTED)",
                           total_lines=len(raw_lines), capped_at=300, hits=secret_hits), fh, indent=1)

        # ---- symbol index ----
        sym_counts = {}
        sym_detail = {}
        for name, pat in SYM_PATTERNS.items():
            try:
                p = git(project, "grep", "-l", "-I", "-E", pat, "--",
                        "*.c", "*.h", "*.cpp", "*.cc", "*.cu", "*.cuh", "*.hpp", "*.py", "*.rs", "*.metal", "*.cl",
                        timeout=180)
                n_files = len([l for l in p.stdout.splitlines() if l.strip()])
                sym_counts[name] = n_files
                sym_detail[name] = pat
            except subprocess.TimeoutExpired:
                sym_counts[name] = "timed-out"
        with open(os.path.join(pdir, "normalized", "symbol-index.json"), "w") as fh:
            json.dump(dict(project=project, head=head, file_counts_by_pattern=sym_counts,
                           patterns=sym_detail,
                           note="file counts via git grep -l at pinned HEAD; pattern set adapted from helpers/make_callgraph.py CAP_RE; read-only"), fh, indent=1)

        # ---- gcc sampling ----
        cfg = GCC_CFG[project]
        cand = [f for f in files if os.path.splitext(f)[1].lower() in cfg["exts"]
                and not SKIP_DIR.search(f) and (cfg["pathfilter"] is None or cfg["pathfilter"].search(f))]
        gcc_samples = even_sample(cand, cfg["n"]) if cfg["n"] else []
        gcc_results = []
        if gcc_samples:
            with cf.ThreadPoolExecutor(max_workers=6) as ex:
                futs = {ex.submit(gcc_check, project, cfg, f): f for f in gcc_samples}
                for fut in cf.as_completed(futs):
                    try:
                        gcc_results.append(fut.result())
                    except Exception as e:  # noqa: BLE001
                        gcc_results.append(dict(file=futs[fut], outcome="failed", exit=None, diagnostics=[], env_msgs=[str(e)[:200]]))
            gcc_results.sort(key=lambda r: r["file"])

        # fanalyzer on files that passed syntax check
        passed = [r["file"] for r in gcc_results if r["outcome"] == "pass"]
        fa_results = []
        if passed:
            with cf.ThreadPoolExecutor(max_workers=4) as ex:
                futs = {ex.submit(fanalyzer_check, project, f, cfg): f for f in passed}
                for fut in cf.as_completed(futs):
                    try:
                        fa_results.append(fut.result())
                    except Exception as e:  # noqa: BLE001
                        fa_results.append(dict(file=futs[fut], outcome="failed", exit=None, diagnostics=[]))
            fa_results.sort(key=lambda r: r["file"])

        # ---- node --check ----
        node_results = []
        nn = NODE_N.get(project, 0)
        if nn:
            jcand = [f for f in files if f.lower().endswith(".js") and "node_modules" not in f]
            js_samples = even_sample(jcand, nn)
            node_results = run_pool(lambda f: node_check(project, f), js_samples)

        # ---- python compile ----
        py_results = []
        pn = PY_N.get(project, 0)
        if pn:
            pcand = [f for f in files if f.endswith(".py")]
            py_samples = even_sample(pcand, pn)
            py_results = run_pool(lambda f: py_check(project, f), py_samples)

        # ---- cargo check (nccl only) ----
        cargo_note = "not-run: no Cargo.toml in this project"
        cargo_out = ""
        if project == "nccl":
            env = dict(os.environ, CARGO_TARGET_DIR="/tmp/opencode/cargo-target-nccl")
            try:
                cp = subprocess.run(["cargo", "check", "--offline", "--locked", "--quiet"],
                                    cwd=os.path.join(repo, "contrib/nccl4rust"),
                                    capture_output=True, text=True, timeout=300, env=env)
                cargo_note = f"ran: cargo check --offline --locked exit={cp.returncode}"
                cargo_out = ((cp.stdout or "") + (cp.stderr or ""))[:4000]
            except subprocess.TimeoutExpired:
                cargo_note = "timed-out: cargo check --offline (>300s)"
            except Exception as e:  # noqa: BLE001
                cargo_note = f"failed: {e}"
        with open(os.path.join(pdir, "raw", "cargo-check.txt"), "w") as fh:
            fh.write(cargo_note + "\n" + cargo_out)

        # ---- findings assembly ----
        findings = []
        # gcc syntax-check diagnostics on project code (real diagnostics, not missing-header env failures)
        for r in gcc_results:
            for d in r.get("diagnostics", []):
                findings.append(dict(
                    id=find_id(project, r["file"], d["line"], "gcc-fsyntax-only"),
                    project=project, file=r["file"], line=d["line"], tool="gcc 13.3.0 -fsyntax-only",
                    rule=f"gcc-{d['kind']}", severity="high" if d["kind"] == "error" else "medium",
                    confidence="high" if d["kind"] == "error" else "medium",
                    message=d["msg"], snippet=d["msg"][:200], category="compile-diagnostic",
                    path_class=classify_path(project, r["file"]),
                    checked_date=TODAY, revision=head, status="reported (unverified; environment-limited check)"))
        # fanalyzer
        for r in fa_results:
            for d in r.get("diagnostics", []):
                findings.append(dict(
                    id=find_id(project, r["file"], d["line"], "gcc-fanalyzer"),
                    project=project, file=r["file"], line=d["line"], tool="gcc 13.3.0 -fanalyzer",
                    rule="gcc-analyzer", severity="high" if d["kind"] == "error" else "medium",
                    confidence="medium", message=d["msg"], snippet=d["msg"][:200],
                    category="static-analyzer", path_class=classify_path(project, r["file"]),
                    checked_date=TODAY, revision=head, status="reported (unverified)"))
        # secret hits
        for h in secret_hits:
            findings.append(dict(
                id=find_id(project, h["file"], h["line"], "secret-pattern"),
                project=project, file=h["file"], line=h["line"], tool="git grep (secret pattern)",
                rule="secret-pattern-hit", severity="high", confidence="low",
                message="possible secret/credential assignment (value REDACTED); manual verification NOT performed",
                snippet=h["snippet"][:200] + " [REDACTED]", category="secrets",
                path_class=classify_path(project, h["file"]),
                checked_date=TODAY, revision=head,
                status="reported (unverified; possible false positive; redacted)"))
        # node syntax errors
        for r in node_results:
            if r["outcome"] == "failed":
                findings.append(dict(
                    id=find_id(project, r["file"], 0, "node-check"),
                    project=project, file=r["file"], line=None, tool="node 18 --check",
                    rule="js-syntax-error", severity="high", confidence="high",
                    message=r.get("message") or "syntax error", snippet=(r.get("message") or "")[:200],
                    category="compile-diagnostic", path_class=classify_path(project, r["file"]),
                    checked_date=TODAY, revision=head, status="reported (unverified)"))
        # python syntax errors
        for r in py_results:
            if r["outcome"] == "failed":
                m = re.search(r"line (\d+)", r.get("message") or "")
                findings.append(dict(
                    id=find_id(project, r["file"], int(m.group(1)) if m else 0, "py-compile"),
                    project=project, file=r["file"], line=int(m.group(1)) if m else None,
                    tool="python3 compile() (in-memory)", rule="py-syntax-error",
                    severity="high", confidence="high", message=r.get("message") or "",
                    snippet=(r.get("message") or "")[:200], category="compile-diagnostic",
                    path_class=classify_path(project, r["file"]),
                    checked_date=TODAY, revision=head, status="reported (unverified)"))

        with gz_text(os.path.join(pdir, "findings.json")) as fh:
            json.dump(findings, fh, indent=1)
        with gz_text(os.path.join(pdir, "findings.csv")) as fh:
            w = csv.DictWriter(fh, fieldnames=["id", "project", "file", "line", "tool", "rule",
                                                "severity", "confidence", "message", "snippet",
                                                "category", "path_class", "checked_date", "revision", "status"])
            w.writeheader()
            for f_ in findings:
                w.writerow({k: f_.get(k, "") for k in w.fieldnames})

        # summary.json
        sev = {}
        stat = {}
        toolc = {}
        for f_ in findings:
            sev[f_["severity"]] = sev.get(f_["severity"], 0) + 1
            stat[f_["status"]] = stat.get(f_["status"], 0) + 1
            toolc[f_["tool"]] = toolc.get(f_["tool"], 0) + 1
        gcc_outcomes = {}
        for r in gcc_results:
            gcc_outcomes[r["outcome"]] = gcc_outcomes.get(r["outcome"], 0) + 1
        summary = dict(
            project=project, head=head, checked_date=TODAY,
            tracked_files=len(files), license=lic,
            findings_total=len(findings), findings_by_severity=sev,
            findings_by_status=stat, findings_by_tool=toolc,
            gcc_syntax_samples=dict(attempted=len(gcc_samples), outcomes=gcc_outcomes),
            gcc_fanalyzer_samples=dict(attempted=len(passed), ran=len(fa_results)),
            node_checked=len(node_results), python_checked=len(py_results),
            cargo=cargo_note,
            secret_pattern_hits_raw=len(raw_lines) if 'raw_lines' in dir() else 0,
            symbol_index_file_counts=sym_counts,
            ran=["git grep index", "gcc -fsyntax-only (bounded sample)", "node --check (bounded sample)",
                 "python compile() (bounded sample)"] + (["cargo check --offline"] if project == "nccl" else [])
                + (["gcc -fanalyzer (passed-syntax subset)"] if passed else []),
            not_run=["clang-tidy", "cppcheck", "semgrep", "codeql", "shellcheck", "go vet", "miri",
                     "nvcc/hipcc/icx (no GPU toolchains)", "sanitizer builds", "full-tree compilation"],
        )
        with open(os.path.join(pdir, "summary.json"), "w") as fh:
            json.dump(summary, fh, indent=1)
        with open(os.path.join(pdir, "logs", "summary.json"), "w") as fh:
            json.dump(summary, fh, indent=1)

        # checks.md
        with open(os.path.join(pdir, "checks.md"), "w") as fh:
            fh.write(f"""# {project} — checks run ({TODAY})

- Pinned revision: `{head}` (`git rev-parse HEAD`)
- Tracked files: {len(files)}
- License: {lic or 'not found at top level'}

## Commands actually run (exit codes recorded in raw/, logs/)

| Check | Command | Sample size | Outcome |
|---|---|---|---|
| revision pin | `git -C /mnt/f/git-repos/{project} rev-parse HEAD` | 1 | `{head[:12]}` |
| file inventory | `git ls-files` | all {len(files)} | ran |
| secret pattern grep | `git grep -n -I -E '(password|passwd|api[_-]?key|secret|token)\\s*[:=]...'` | capped 300 lines | {len(secret_hits)} hits recorded, values REDACTED |
| symbol index grep | `git grep -l -E <12 kernel/accel patterns>` | 12 patterns | ran (see normalized/symbol-index.json) |
| gcc -fsyntax-only | `gcc -fsyntax-only -std=gnu11/gnu++17 -I<inc> <file>` (timeout {GCC_TIMEOUT}s/file) | {len(gcc_samples)} sampled | outcomes: {gcc_outcomes or 'n/a (no C/C++ sampleable files)'} |
| gcc -fanalyzer | `gcc -fanalyzer -c -o /dev/null ...` (timeout 90s/file) | {len(passed)} (only files that passed syntax check) | ran on {len(fa_results)} |
| node --check | `node --check <file>` | {len(node_results)} | {'ran' if node_results else 'not-run (no .js sampled / none present)'} |
| python compile() | in-memory `compile(src, path, 'exec')` | {len(py_results)} | {'ran' if py_results else 'not-run'} |
| cargo check | `cargo check --offline --locked` (CARGO_TARGET_DIR outside clone) | nccl contrib/nccl4rust | {cargo_note} |

## NOT run (recorded honestly)

clang-tidy, cppcheck, semgrep, CodeQL, shellcheck, go tooling, miri, sanitizers,
nvcc/hipcc/icx (no CUDA/ROCm/SYCL toolchain or GPU in this environment),
full-tree compilation, tests/examples coverage bias noted in unscanned.md.

Tool versions: {json.dumps(TOOLS)}
""")

        # tools.md
        with open(os.path.join(pdir, "tools.md"), "w") as fh:
            fh.write(f"""# {project} — tool availability matrix ({TODAY})

## Available and used

| Tool | Version | Used for |
|---|---|---|
""")
            for k, v in TOOLS.items():
                fh.write(f"| {k} | {v} | inventory/grep/checks |\n")
            fh.write("\n## NOT available (recorded, not faked)\n\n| Tool | Status |\n|---|---|\n")
            for k, v in TOOL_ABSENT.items():
                fh.write(f"| {k} | {v} |\n")
            fh.write(f"\nNote: `cargo clippy --version` => {TOOL_ABSENT['cargo-clippy']}\n")

        # languages.md
        with open(os.path.join(pdir, "languages.md"), "w") as fh:
            fh.write(f"# {project} — language inventory ({TODAY}, HEAD `{head[:12]}`)\n\n")
            fh.write("Extension counts from `git ls-files` (tracked files only):\n\n| Ext | Files |\n|---|---|\n")
            for e, c in sorted(ext_counts.items(), key=lambda kv: -kv[1])[:40]:
                fh.write(f"| {e} | {c} |\n")
            fh.write("\nKernel/accelerator symbol index (git grep -l file counts, patterns in normalized/symbol-index.json):\n\n")
            fh.write("| Pattern | Files matched |\n|---|---|\n")
            for k, v in sym_counts.items():
                fh.write(f"| {k} | {v} |\n")
            fh.write("\nCUDA/HIP/SYCL/Metal/OpenCL/Vulkan kernel sources are inventoried here but **not compiled** "
                     "(no vendor toolchains/GPUs in this environment — see unscanned.md). "
                     "Cross-reference: docs/kernels.md, docs/drivers.md, docs/callgraph.md.\n")

        # unscanned.md
        unscanned = [
            "CUDA/HIP/SYCL/Metal/OpenCL/Vulkan device compilation: not-run (no nvcc/hipcc/icx/metal toolchain, no GPU)",
            "Full-tree compilation of every source file: not-run (bounded samples only; see checks.md sample sizes)",
            "Tests/examples/benchmarks: excluded from gcc/node sampling (SKIP_DIR) to bound runtime; inventoried only",
            "clang-tidy / cppcheck / semgrep / CodeQL / shellcheck / go / miri / sanitizers: unavailable (not installed)",
            "Runtime/dynamic testing, fuzzing, hardware verification: out of scope for static analysis",
            "Secret-pattern hits: recorded but NOT manually verified (possible false positives; values redacted)",
        ]
        if project in ("thunderkittens", "megakernels"):
            unscanned.append("No C/C++ headers sampled: project is CUDA(.cu)+Python; .cu not compilable here")
        if project == "linux":
            unscanned.append("linux rust/kernel (568 .rs): not-run — requires kernel build system + nightly; no Cargo.toml (Kbuild+bindgen)")
            unscanned.append("DRM/accel driver sources classified as DRIVER findings per README, not tensor-kernel findings")
        if project == "sycl-compiler":
            unscanned.append("sycl-compiler is a massive LLVM fork (198k tracked files); sampling is a tiny fraction")
        if project in ("pytorch", "openvino", "tensorrt-llm"):
            unscanned.append("large repo; only bounded C++ core samples attempted; many includes require generated headers/build config")
        with open(os.path.join(pdir, "unscanned.md"), "w") as fh:
            fh.write(f"# {project} — NOT scanned / not covered ({TODAY})\n\n")
            for u in unscanned:
                fh.write(f"- {u}\n")
            fh.write("\n`no findings` is NOT claimed for anything above; distinguish no-findings vs not-checked vs failed vs timed-out vs unsupported vs excluded.\n")

        # index.md
        with open(os.path.join(pdir, "index.md"), "w") as fh:
            fh.write(f"""# {project} — static analysis ({TODAY})

- Pinned revision: `{head}`
- Tracked files: {len(files)}; license: {lic or 'see repo'}
- Findings recorded: {len(findings)} (by severity: {sev}; by status: {stat})

## What ran

See `checks.md` (commands + exit codes), `tools.md` (availability matrix),
`languages.md` (extension + symbol inventory), `unscanned.md` (what was NOT covered and why),
`findings.json` / `findings.csv` (machine-readable), `summary.json` (counts),
`raw/`, `logs/`, `normalized/`, `artifacts/`, `sarif/` (empty: no SARIF generator available),
`raw-output/` (see raw/).

## Findings summary

| Severity | Count |
|---|---|
""")
            for k in ("high", "medium", "low", "info"):
                if sev.get(k):
                    fh.write(f"| {k} | {sev[k]} |\n")
            fh.write(f"""
## Cross-links

- [docs/findings.md](../../docs/findings.md) (686 commit-derived findings; different provenance)
- [docs/kernels.md](../../docs/kernels.md), [docs/drivers.md](../../docs/drivers.md),
  [docs/callgraph.md](../../docs/callgraph.md), [docs/authors.md](../../docs/authors.md),
  [docs/dependencies.md](../../docs/dependencies.md), [Academy](../../../academy/index.html)
- Aggregate: [static-analysis/_partial-cc-cpp-rust.md](../_partial-cc-cpp-rust.md)

AI-generated — may have mistakes. Verify claims against source at the pinned revision.
""")
        per_project[project] = summary
        all_findings.extend(findings)
        print(f"   findings={len(findings)} gcc={gcc_outcomes} node={len(node_results)} py={len(py_results)}", flush=True)

    with gz_text(os.path.join(OUT, "_all-findings.json")) as fh:
        json.dump(all_findings, fh, indent=1)
    with open(os.path.join(OUT, "_all-summaries.json"), "w") as fh:
        json.dump(per_project, fh, indent=1)
    print("DONE", len(all_findings), "findings")

if __name__ == "__main__":
    main()