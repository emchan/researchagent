#!/usr/bin/env python3
"""Probe GitHub repos from a list file (one owner/repo per line). TSV out."""
import sys, time
from refutils import github_repo

for line in open(sys.argv[1]):
    line = line.strip()
    if not line or line.startswith("#"):
        continue
    d = github_repo(line)
    if "error" in d:
        print(f"ERR\t{line}\t{d['error']}", flush=True)
    else:
        print(f"OK\t{line}\tstars={d['stars']}\tpushed={d['pushed_at']}", flush=True)
    time.sleep(2)
