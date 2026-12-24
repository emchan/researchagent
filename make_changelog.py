#!/usr/bin/env python3
"""Generate changelog.md: every commit on the current branch (grouped by date,
with GitHub commit links) plus the uncommitted working-tree state (with relative
file links). Run from the repo root: python3 make_changelog.py"""
import subprocess, collections, datetime, os

REPO = os.path.dirname(os.path.abspath(__file__))
os.chdir(REPO)
BRANCH = subprocess.run(["git", "branch", "--show-current"], capture_output=True, text=True).stdout.strip()
REMOTE = "https://github.com/emchan/researchagent"

log = subprocess.run(["git", "log", "--pretty=%h|%ad|%s", "--date=short", "HEAD"],
                     capture_output=True, text=True, check=True).stdout.strip().splitlines()
by_date = collections.OrderedDict()
for line in log:
    h, d, s = line.split("|", 2)
    by_date.setdefault(d, []).append((h, s))

status = subprocess.run(["git", "status", "--porcelain"], capture_output=True, text=True, check=True).stdout.splitlines()
dirty = collections.OrderedDict()
for line in status:
    st, path = line[:2], line[3:].strip()
    if '"' in path:
        path = path.strip('"')
    top = path.split("/")[0] if "/" in path else path
    dirty.setdefault(top, []).append((st.strip(), path))

today = datetime.date.today().isoformat()
out = []
out.append("# Changelog")
out.append("")
out.append(f"Generated {today} from the working tree on branch `{BRANCH}` "
           f"({len(log)} commits). Commit hashes link to {REMOTE}/commit/<hash>; "
           "working-tree entries link by relative path. Published site: "
           "https://emchan.github.io/researchagent/.")
out.append("")
out.append("## Working tree (uncommitted)")
out.append("")
if dirty:
    for top, entries in dirty.items():
        out.append(f"### {top}")
        out.append("")
        for st, path in entries:
            tag = {"M": "modified", "??": "new", "D": "deleted", "R": "renamed"}.get(st, st)
            out.append(f"- `{tag}` [{path}]({path})")
        out.append("")
else:
    out.append("_clean tree_")
    out.append("")
out.append("## Committed history")
out.append("")
for d, commits in by_date.items():
    out.append(f"### {d} ({len(commits)} commits)")
    out.append("")
    for h, s in commits:
        out.append(f"- [{h}]({REMOTE}/commit/{h}) {s}")
    out.append("")
out = ["{% raw %}"] + out + ["{% endraw %}"]
with open("changelog.md", "w", encoding="utf-8") as f:
    f.write("\n".join(out))
print(f"wrote changelog.md: {len(log)} commits, {len(dirty)} dirty top-level groups")
