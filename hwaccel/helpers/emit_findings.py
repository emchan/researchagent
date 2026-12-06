#!/usr/bin/env python3
"""Emit curated findings into findings.db and docs/findings.md."""
import sqlite3, subprocess, os, sys, json, collections
BASE = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
REPO = os.path.join(BASE, "git-repos")
DB = os.path.join(BASE, "findings.db")
FINDINGS = os.path.join(BASE, "docs/findings.md")

def git(repo, *args, check=True):
    p = subprocess.run(["git", "-C", os.path.join(REPO, repo)] + list(args),
                       text=True, errors="replace", capture_output=True)
    if check and p.returncode != 0:
        return None
    return p.stdout.strip()

def get_commit(repo, short):
    out = git(repo, "log", "-1", short, "--format=%H|%ad|%an|%s", "--date=short")
    if not out or not out[0]:
        return None
    h, d, a, m = out.split("\n")[0].split("|", 3)
    files = git(repo, "show", "--name-only", "--format=", short)
    if not files or not files.strip():
        # merge commits (PR merges) show no files; diff against the first parent
        files = git(repo, "diff-tree", "-r", "--name-only", "--no-commit-id", short + "^", short)
    def looks_source(p):
        import re
        base = os.path.basename(p)
        if base in (".gitignore",) or re.match(r"\.(md|rst|txt|doc|log|cfg|cmake)$", base, re.I): return False
        if base.endswith((".cpp",".hpp",".hh",".h",".cc",".c",".cu",".cxx",".py",".rs",".ipp",".hxx")): return True
        return True
    f = ""
    if files:
        for ln in files.split("\n"):
            ln=ln.strip()
            if ln and looks_source(ln):
                f = ln; break
        if not f:
            for ln in files.split("\n"):
                ln=ln.strip()
                if ln: f=ln; break
    return {"full": h, "date": d, "author": a, "msg": m, "file": f or "(multi/unknown)"}


def render_findings():
    conn = sqlite3.connect(DB); c = conn.cursor()
    rows = c.execute("select id,project,commit_id,file,message,notes,backend,author,date from findings order by id").fetchall()
    out = "# Non-CUDA Hardware Optimization — Findings\n\n"
    out += "One section per optimization / bug / hang / fix / improvement. Generated from `findings.db`;\n"
    out += "commit hashes are full SHAs, authors and dates come from the commits themselves.\n\n"
    for i,(rid,project,commit,file,msg,notes,backend,author,date) in enumerate(rows,1):
        out += "## %d. %s \u2014 %s\n\n" % (i, project, msg)
        out += "- **Commit:** `%s`\n" % commit
        out += "- **Author / Date:** %s (%s)\n" % (author or "(unknown)", date or "?")
        out += "- **File:** `%s`\n" % (file or "(unknown)")
        out += "- **Backend:** `%s`\n" % backend
        out += "- **Notes:** %s\n\n" % notes
    open(FINDINGS,"w").write(out)
    return len(rows)


def render_project_files():
    """Write docs/software/<project>.md for every project (README step 4)."""
    conn = sqlite3.connect(DB)
    c = conn.cursor()
    projects = [r[0] for r in c.execute("select distinct project from findings order by project")]
    made = []
    for project in projects:
        rows = c.execute("select id,commit_id,file,message,notes,backend,author,date "
                         "from findings where project=? order by id", (project,)).fetchall()
        by_be = collections.defaultdict(list)
        for r in rows:
            by_be[r[5]].append(r)
        out = f"# Findings — {project}\n\n"
        out += f"Generated from [`findings.db`](../../findings.db) — {len(rows)} findings across "
        out += f"{len(by_be)} backend" + ("s" if len(by_be) != 1 else "") + ". See also [`findings.md`](../findings.md) (all projects) and "
        out += "[`findings.html`](../findings.html) (interactive).\n\n"
        out += "## Summary table\n\n"
        out += "| Backend | Findings | Latest commit (date) | Example |\n|---|---:|---|---|\n"
        for backend, be_rows in sorted(by_be.items(), key=lambda kv: -len(kv[1])):
            last = max(be_rows, key=lambda r: r[7])
            ex = last[3].replace("|", "\\|")[:90]
            out += f"| `{backend}` | {len(be_rows)} | `{last[1][:12]}` ({last[7]}) | {ex} |\n"
        out += f"| **all** | **{len(rows)}** | | |\n\n"
        out += "## Findings\n\n"
        for i, (rid, commit, file, msg, notes, backend, author, date) in enumerate(rows, 1):
            out += f"### {i}. {msg}\n\n"
            out += f"- **Commit:** `{commit}`\n"
            out += f"- **Author / Date:** {author} ({date})\n"
            out += f"- **File:** `{file}`\n"
            out += f"- **Backend:** `{backend}`\n"
            out += f"- **Notes:** {notes}\n\n"
        path = os.path.join(BASE, "docs", "software", f"{project}.md")
        open(path, "w").write(out)
        made.append((project, len(rows)))
    conn.close()
    return made

def emit(pairs):
    conn = sqlite3.connect(DB); c = conn.cursor()
    existing = open(FINDINGS).read() if os.path.exists(FINDINGS) else ""
    sections = []; n = 0
    for i, (project, short, notes, backend) in enumerate(pairs):
        info = get_commit(project, short)
        if not info:
            print(f"MISS {project} {short}", file=sys.stderr); continue
        dup = c.execute("select id from findings where commit_id=?", (info["full"],)).fetchone()
        if dup:
            print(f"SKIP duplicate commit {project} {info['full'][:12]} (already row {dup[0]})",
                  file=sys.stderr)
            continue
        c.execute("INSERT INTO findings(project,file,commit_id,message,notes,backend,author,date)"
                  " VALUES (?,?,?,?,?,?,?,?)",
                  (project, info["file"], info["full"], info["msg"], notes, backend,
                   info["author"], info["date"]))
        n += 1
        sections.append(
            "## %d. %s — %s\n\n"
            "- **Commit:** `%s`\n"
            "- **Author / Date:** %s (%s)\n"
            "- **File:** `%s`\n"
            "- **Backend:** `%s`\n"
            "- **Notes:** %s\n" %
            (i+1, project, info["msg"], info["full"], info["author"], info["date"],
             info["file"], backend, notes))
    content = existing.rstrip("\n")
    if sections:
        content += "\n\n\n" + "\n".join(sections).rstrip() + "\n"
    open(FINDINGS, "w").write(content)
    conn.commit(); conn.close()
    print(f"OK: inserted {n} findings from {len(pairs)} requested.")

if __name__ == "__main__":
    if sys.argv[1] == "--render":
        print("rendered", render_findings(), "sections")
    elif sys.argv[1] == "--render-project":
        made = render_project_files()
        print("wrote", len(made), "per-project findings files:", made)
    else:
        pairs = json.load(open(sys.argv[1]))
        emit(pairs)
