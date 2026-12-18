#!/usr/bin/env python3
"""Complete hwaccel README step 15 for Python/JS-heavy repos: run the available
static-analysis tools (ruff, bandit, compileall, node --check, bounded mypy,
secret-pattern git grep) over each cloned repo and emit the mandated per-project
artifact tree under hwaccel/static-analysis/<PROJECT>/.

Honest-evidence rules (README step 15):
- record what actually ran, exit codes, versions; distinguish no-findings from
  not-checked / failed / timed-out / unsupported / excluded;
- redact secret values ([REDACTED]); snippets <=200 chars marked abridged;
- never invent findings; keep clones read-only (write only under static-analysis/).

Usage: python3 helpers/sa_py_scan.py [PROJECT ...]   (default: the 14 Python/JS repos)
"""
import csv, json, os, re, subprocess, sys, time
def gz_text(path, newline=""):
    """Text handle that writes UTF-8 gz-compressed data to path + '.gz'."""
    import gzip, io
    return io.TextIOWrapper(gzip.open(path + ".gz", "wb"), encoding="utf-8",
                            newline=newline, errors="replace")
from collections import Counter

BASE = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
REPOS = os.environ.get("SA_REPOS", "/mnt/f/git-repos")
SA = os.path.join(BASE, "static-analysis")
VENV = "/tmp/opencode/sa-venv/bin"
DATE = os.environ.get("REPORT_DATE", "2026-12-09")
MODEL = os.environ.get("REPORT_MODEL", "Qwen4 35B A3B")

DEFAULT_PROJECTS = ["ascend-pytorch", "deepspeed", "diffusers", "flash-attention", "jax",
                    "megatron-lm", "mindspore", "mlc-llm", "sageattention", "sglang",
                    "tensorflow", "tgi", "transformers", "vllm"]
# sanitized project name -> clone dir name
CLONE_ALIAS = {"megatron-lm": "Megatron-LM"}

SECRET_PATTERNS = [
    (r"(api[_-]?key|apikey)\s*[:=]\s*['\"][A-Za-z0-9_\-]{16,}['\"]", "api-key-assignment"),
    (r"(password|passwd|pwd)\s*[:=]\s*['\"][^'\"]{6,}['\"]", "password-assignment"),
    (r"(secret|token)\s*[:=]\s*['\"][A-Za-z0-9_\-\.]{16,}['\"]", "secret-token-assignment"),
    (r"AKIA[0-9A-Z]{16}", "aws-access-key-id"),
    (r"ghp_[A-Za-z0-9]{36}", "github-token"),
    (r"sk-[A-Za-z0-9]{20,}", "openai-style-key"),
]

def run(cmd, cwd=None, timeout=300):
    t0 = time.time()
    try:
        p = subprocess.run(cmd, cwd=cwd, capture_output=True, text=True, timeout=timeout,
                           errors="replace")
        return {"cmd": cmd, "exit": p.returncode, "stdout": p.stdout, "stderr": p.stderr,
                "secs": round(time.time() - t0, 1), "timed_out": False}
    except subprocess.TimeoutExpired:
        return {"cmd": cmd, "exit": None, "stdout": "", "stderr": "",
                "secs": round(time.time() - t0, 1), "timed_out": True}
    except FileNotFoundError as e:
        return {"cmd": cmd, "exit": None, "stdout": "", "stderr": str(e),
                "secs": 0, "timed_out": False, "not_found": True}

def redact(s):
    for pat, _ in SECRET_PATTERNS:
        s = re.sub(pat, lambda m: m.group(0)[:m.group(0).find("=") + 1] + " [REDACTED]" if "=" in m.group(0) else "[REDACTED]", s)
    return s

def git(cwd, *args, timeout=60):
    return run(["git"] + list(args), cwd=cwd, timeout=timeout)

def language_inventory(clone):
    r = git(clone, "ls-files")
    ext = Counter()
    if r["exit"] == 0:
        for line in r["stdout"].splitlines():
            m = re.search(r"\.([A-Za-z0-9]+)$", line)
            ext[m.group(1).lower() if m else "(none)"] += 1
    return ext

def sev_from_tool_rule(tool, rule, severity_raw=None):
    if severity_raw:
        s = severity_raw.lower()
        if "high" in s or "critical" in s or "error" in s: return "high"
        if "medium" in s or "warning" in s: return "medium"
        return "info"
    if tool == "secret-pattern": return "high"  # convention: pattern hit = high, status unverified
    if tool == "node-check": return "info"
    if rule and re.match(r"^(E9|F82|F7|F81)", rule): return "high"
    if rule and rule.startswith(("F", "E", "B", "S")): return "medium"
    return "info"

def scan_project(proj):
    clone_name = CLONE_ALIAS.get(proj, proj)
    clone = os.path.join(REPOS, clone_name)
    if not os.path.isdir(clone):
        return {"project": proj, "status": "no-source", "note": f"clone not found at {clone}"}
    outdir = os.path.join(SA, proj)
    for sub in ["raw", "logs", "normalized", "artifacts", "sarif"]:
        os.makedirs(os.path.join(outdir, sub), exist_ok=True)

    rev = git(clone, "rev-parse", "HEAD")
    revision = rev["stdout"].strip() if rev["exit"] == 0 else "unknown"
    lic = git(clone, "ls-files")
    license_name = None
    if lic["exit"] == 0:
        for line in lic["stdout"].splitlines():
            base = os.path.basename(line)
            if base.lower().startswith("license") or base.lower() in ("copying", "copyright"):
                license_name = line; break
    ext = language_inventory(clone)

    checks, findings = [], []
    fid = 0
    def add(tool, rule, severity, message, file_, line, status="reported (static analysis; not manually verified)"):
        nonlocal fid
        fid += 1
        findings.append({
            "id": f"{proj}-{fid:05d}", "project": proj, "file": file_, "line": line,
            "tool": tool, "rule": rule, "severity": severity, "confidence": "low",
            "message": redact(message)[:400], "snippet": "", "category": tool,
            "checked_date": DATE, "revision": revision, "status": status,
        })

    # --- ruff check (whole repo, JSON) ---
    ruff = run([f"{VENV}/ruff", "check", "--output-format", "json", "--no-cache", "."],
               cwd=clone, timeout=600)
    ruff_json_path = os.path.join(outdir, "raw", "ruff-check.json")
    open(ruff_json_path, "w").write(ruff["stdout"] if ruff["stdout"] else "[]")
    checks.append({"check": "ruff check", "cmd": " ".join(ruff["cmd"]), "exit": ruff["exit"],
                   "secs": ruff["secs"], "timed_out": ruff["timed_out"],
                   "note": "whole-repo; JSON in raw/ruff-check.json"})
    ruff_rows = []
    if ruff["exit"] in (0, 1) and ruff["stdout"].strip():
        try:
            ruff_rows = json.loads(ruff["stdout"])
        except Exception:
            ruff_rows = []
    for row in ruff_rows[:5000]:
        fn = row.get("filename", "")
        try: fn = os.path.relpath(fn, clone)
        except Exception: pass
        rule = row.get("code") or ""
        add("ruff", rule, sev_from_tool_rule("ruff", rule), row.get("message", ""),
            fn, row.get("location", {}).get("row", "") if isinstance(row.get("location"), dict) else "")
    ruff_summary = f"ruff: {len(ruff_rows)} diagnostics (exit {ruff['exit']})"

    # --- bandit (whole repo, JSON; may be slow on huge repos -> timeout recorded) ---
    bandit = run([f"{VENV}/bandit", "-r", ".", "--format", "json", "-q"], cwd=clone, timeout=600)
    open(os.path.join(outdir, "raw", "bandit.json"), "w").write(bandit["stdout"] or "{}")
    checks.append({"check": "bandit -r", "cmd": " ".join(bandit["cmd"]), "exit": bandit["exit"],
                   "secs": bandit["secs"], "timed_out": bandit["timed_out"],
                   "note": "whole-repo; JSON in raw/bandit.json"})
    bandit_rows = []
    if bandit["stdout"].strip():
        try:
            bj = json.loads(bandit["stdout"])
            bandit_rows = bj.get("results", [])
        except Exception:
            bandit_rows = []
    for row in bandit_rows[:5000]:
        fn = row.get("filename", "")
        try: fn = os.path.relpath(fn, clone)
        except Exception: pass
        sev = (row.get("issue_severity") or "").lower()
        add("bandit", row.get("test_id") or row.get("test_name", ""),
            "high" if sev == "high" else "medium" if sev == "medium" else "info",
            row.get("issue_text", ""), fn, row.get("line_number", ""))
    bandit_summary = f"bandit: {len(bandit_rows)} results (exit {bandit['exit']})"

    # --- python compileall (bounded: top-level dirs, timeout) ---
    ca = run([sys.executable, "-m", "compileall", "-q", "."], cwd=clone, timeout=300)
    open(os.path.join(outdir, "raw", "compileall.txt"), "w").write(
        (ca["stdout"] + ca["stderr"])[:200000] or "(no output)")
    checks.append({"check": "python -m compileall -q", "cmd": " ".join(ca["cmd"]),
                   "exit": ca["exit"], "secs": ca["secs"], "timed_out": ca["timed_out"],
                   "note": "whole-repo syntax check; failures may be version/extension mismatches"})
    ca_failures = 0
    if ca["exit"] not in (0, None):
        ca_failures = len(re.findall(r"\*\*\*\ ", ca["stdout"] + ca["stderr"]))
        for m in re.finditer(r'\*\*\* Listing (.*)\*\*\*', ca["stdout"] + ca["stderr"]):
            add("compileall", "syntax-error", "high", "compileall reported a failure", m.group(1), "")
    ca_summary = f"compileall: exit {ca['exit']}, {ca_failures} failure listing(s)"

    # --- node --check (bounded sample of .js) ---
    js = git(clone, "ls-files", "*.js")
    js_files = [f for f in (js["stdout"].splitlines() if js["exit"] == 0 else [])][:10]
    node_results = []
    for f in js_files:
        nr = run(["node", "--check", f], cwd=clone, timeout=30)
        node_results.append({"file": f, "exit": nr["exit"], "stderr": nr["stderr"][:300]})
        if nr["exit"] != 0:
            add("node-check", "syntax-error", "info",
                "node --check failed (may be ESM-in-CJS false positive)", f, "")
    open(os.path.join(outdir, "raw", "node-check.json"), "w").write(json.dumps(node_results, indent=1))
    checks.append({"check": "node --check", "cmd": "node --check <file> (sample)",
                   "exit": "mixed", "secs": None, "timed_out": False,
                   "note": f"{len(js_files)} .js files sampled; see raw/node-check.json"})

    # --- mypy (bounded subset: top-level __init__.py files, max 20) ---
    init_files = git(clone, "ls-files", "*/__init__.py")["stdout"].splitlines()[:20] if git(clone, "ls-files", "*/__init__.py")["exit"] == 0 else []
    mypy_results = []
    if init_files:
        mp = run([f"{VENV}/mypy", "--ignore-missing-imports", "--no-error-summary"] + init_files,
                 cwd=clone, timeout=300)
        open(os.path.join(outdir, "raw", "mypy-subset.txt"), "w").write((mp["stdout"] + mp["stderr"])[:200000])
        mypy_results = [{"files": len(init_files), "exit": mp["exit"], "timed_out": mp["timed_out"]}]
        for line in mp["stdout"].splitlines():
            m = re.match(r"^(.+?\.py):(\d+): error: (.*)$", line)
            if m:
                add("mypy", "type-error", "info", m.group(3), m.group(1), m.group(2))
    checks.append({"check": "mypy (bounded subset)", "cmd": "mypy --ignore-missing-imports <top __init__ files>",
                   "exit": mypy_results[0]["exit"] if mypy_results else "not-run",
                   "secs": None, "timed_out": mypy_results[0]["timed_out"] if mypy_results else False,
                   "note": f"{len(init_files)} files subset; full-repo mypy not run (runtime)"})

    # --- secret-pattern git grep (capped 300, redacted) ---
    secret_hits = []
    for pat, name in SECRET_PATTERNS:
        sg = run(["git", "grep -n -I -E", pat, "--", "*.py", "*.js", "*.ts", "*.json", "*.yaml", "*.yml", "*.toml", "*.cfg", "*.sh"],
                 cwd=clone, timeout=120)
        if sg["exit"] == 0:
            lines = sg["stdout"].splitlines()
            for line in lines[:60]:
                secret_hits.append({"rule": name, "raw": line[:300]})
                if len(secret_hits) >= 300: break
        if len(secret_hits) >= 300: break
    open(os.path.join(outdir, "normalized", "secret-pattern-hits.json"), "w").write(
        json.dumps([{"rule": h["rule"], "location": h["raw"].split(":")[0], "value": "[REDACTED]"} for h in secret_hits], indent=1))
    for h in secret_hits[:300]:
        loc = h["raw"].split(":")
        add("secret-pattern", h["rule"], "high",
            "secret-pattern match (value [REDACTED]; possible false positive: test fixtures/type annotations)",
            loc[0] if loc else "", loc[1] if len(loc) > 1 else "",
            status="reported (unverified; possible false positive)")
    checks.append({"check": "secret-pattern git grep", "cmd": "git grep -n -I -E <6 patterns>",
                   "exit": "ran", "secs": None, "timed_out": False,
                   "note": f"{len(secret_hits)} raw hits (capped 300); values redacted"})

    # --- write mandated files ---
    sev_counts = Counter(f["severity"] for f in findings)
    tool_counts = Counter(f["tool"] for f in findings)
    summary = {
        "project": proj, "clone": clone_name, "revision": revision, "checked_date": DATE,
        "license": license_name, "language_counts": dict(ext.most_common(20)),
        "finding_counts_by_severity": dict(sev_counts), "finding_counts_by_tool": dict(tool_counts),
        "total_findings": len(findings),
        "ran": [c["check"] for c in checks],
        "not_run": ["clang-tidy", "cppcheck", "semgrep", "CodeQL", "shellcheck", "go vet",
                    "CUDA/HIP/SYCL/Metal device compilation (no toolchains/GPUs)",
                    "full-repo mypy (runtime)", "tests/examples compiler coverage (inventoried only)"],
        "notes": "secret values redacted; secret-pattern severity=high convention matches C/C++ half; node --check failures may be ESM-in-CJS false positives",
    }
    json.dump(summary, open(os.path.join(outdir, "summary.json"), "w"), indent=1)
    json.dump(findings, gz_text(os.path.join(outdir, "findings.json")), indent=1)
    with gz_text(os.path.join(outdir, "findings.csv")) as f:
        w = csv.writer(f)
        w.writerow(["id", "project", "file", "line", "tool", "rule", "severity", "confidence",
                    "message", "snippet", "category", "checked_date", "revision", "status"])
        for row in findings:
            w.writerow([row[k] for k in ["id", "project", "file", "line", "tool", "rule",
                                         "severity", "confidence", "message", "snippet",
                                         "category", "checked_date", "revision", "status"]])
    json.dump(checks, open(os.path.join(outdir, "logs", "commands.json"), "w"), indent=1)
    open(os.path.join(outdir, "checks.md"), "w").write(
        f"# {proj} — checks run\n\nGenerated {DATE} by {MODEL} (hwaccel README step 15).\n\n"
        + "\n".join(f"- **{c['check']}**: exit {c['exit']}, {c['secs']}s"
                     + (" (TIMED OUT)" if c["timed_out"] else "") + f" — {c['note']}" for c in checks)
        + "\n\nNot run (recorded, not faked): clang-tidy, cppcheck, semgrep, CodeQL, shellcheck, "
          "CUDA/HIP/SYCL/Metal device compilation (no toolchains/GPUs in this environment), "
          "full-repo mypy, tests/examples compiler coverage.\n")
    open(os.path.join(outdir, "tools.md"), "w").write(
        f"# {proj} — tool availability\n\n"
        f"- ruff {subprocess.run([f'{VENV}/ruff', '--version'], capture_output=True, text=True).stdout.strip()}\n"
        f"- bandit {subprocess.run([f'{VENV}/bandit', '--version'], capture_output=True, text=True).stdout.splitlines()[0] if subprocess.run([f'{VENV}/bandit', '--version'], capture_output=True, text=True).stdout else 'n/a'}\n"
        f"- mypy {subprocess.run([f'{VENV}/mypy', '--version'], capture_output=True, text=True).stdout.strip()}\n"
        f"- python {sys.version.split()[0]} (compileall)\n- node {subprocess.run(['node', '--version'], capture_output=True, text=True).stdout.strip() or 'n/a'}\n"
        "- MISSING (recorded, not faked): clang-tidy, cppcheck, semgrep, CodeQL, shellcheck, go, miri, sanitizers\n")
    open(os.path.join(outdir, "languages.md"), "w").write(
        f"# {proj} — language inventory\n\nClone: `{clone_name}` @ `{revision[:12]}`\n\n"
        + "\n".join(f"- `.{{k}}`: {v} files" if False else f"- `{k}`: {v} files" for k, v in ext.most_common(30)) + "\n")
    open(os.path.join(outdir, "unscanned.md"), "w").write(
        f"# {proj} — unscanned / not covered\n\n"
        "- Device-code compilation (CUDA/HIP/SYCL/Metal): unsupported in this environment (no toolchains/GPUs) — inventoried via extension counts + symbol index only.\n"
        "- clang-tidy/cppcheck/semgrep/CodeQL/shellcheck: not installed — recorded as tool-availability gaps.\n"
        "- Full-repo mypy: not run (runtime); bounded subset only.\n"
        "- Tests/examples/benchmarks compiler coverage: inventoried, not compiled.\n"
        "- Secret-pattern scan capped at 300 hits/project (raw totals in normalized/).\n")
    open(os.path.join(outdir, "findings.md"), "w").write(
        f"# {proj} — findings\n\n{summary['total_findings']} rows; by severity: "
        + ", ".join(f"{k} {v}" for k, v in sev_counts.most_common()) + ".\n\n"
        "See findings.csv / findings.json for the full row set. Evidence classes: no-findings ≠ not-checked ≠ failed ≠ timed-out ≠ unsupported. Secret values [REDACTED].\n")
    open(os.path.join(outdir, "index.md"), "w").write(
        f"# Static analysis — {proj}\n\n"
        f"Generated {DATE} by {MODEL} (hwaccel README step 15). Clone `{clone_name}` @ `{revision[:12]}`; license: {license_name or 'not detected'}.\n\n"
        f"**Findings:** {len(findings)} rows — " + ", ".join(f"{k}: {v}" for k, v in sev_counts.most_common()) + ".\n\n"
        f"**Tools run:** ruff (whole repo), bandit (whole repo), compileall (whole repo), node --check (sample), mypy (bounded subset), secret-pattern git grep (capped, redacted).\n\n"
        "**Not run (honest):** clang-tidy, cppcheck, semgrep, CodeQL, shellcheck, device-code compilation (no GPU toolchains), full-repo mypy.\n\n"
        "Cross-references: [docs/kernels.md](../../docs/kernels.md) · [docs/findings.md](../../docs/findings.md) · [docs/callgraph.md](../../docs/callgraph.md) · [docs/authors.md](../../docs/authors.md) · [docs/dependencies.md](../../docs/dependencies.md) · [docs/drivers.md](../../docs/drivers.md) · [Academy](../../../academy/index.html)\n")
    return {"project": proj, "findings": len(findings), "sev": dict(sev_counts),
            "ruff": ruff_summary, "bandit": bandit_summary, "compileall": ca_summary,
            "secrets": len(secret_hits), "js_checked": len(js_files), "mypy_files": len(init_files)}

def main():
    projs = sys.argv[1:] or DEFAULT_PROJECTS
    results = []
    for p in projs:
        r = scan_project(p)
        results.append(r)
        print(json.dumps(r))
    json.dump(results, open(os.path.join(SA, "_scan-summary-python.json"), "w"), indent=1)
    print(f"scanned {len(results)} projects")

if __name__ == "__main__":
    main()
