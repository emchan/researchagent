#!/usr/bin/env python3
"""check_leaked_js.py — census for leaked/unescaped injected JavaScript.

Defect class (found 2026-12-19 in agentic-ecosystem, isagent, llm example outputs):
the table-wrap / reader-control injector writes a `<script>` block; on some pages the
opening `<script>` tag went missing, so the injected JS leaked into the page as raw
visible text (and the injection never ran). This script censuses every published HTML
for that class:

  1. raw JS text nodes that look like an injected IIFE outside any <script> block
     (the `raTwrapGo` marker and any `(function(){` text outside script blocks);
  2. unbalanced <script>/</script> counts per file.

Usage: python3 check_leaked_js.py [glob ...]   (default: all published HTML)
Exit code 0 = clean, 1 = leaked JS found.
"""
import glob
import re
import sys

MARKERS = ("(function(){function raTwrapGo",)


def census(fn):
    s = open(fn, encoding="utf-8").read()
    opens = [m.start() for m in re.finditer(r"<script\b", s)]
    closes = [m.start() for m in re.finditer(r"</script>", s)]
    leaked = 0
    for mark in MARKERS:
        for m in re.finditer(re.escape(mark), s):
            p = m.start()
            inside = sum(1 for o in opens if o < p) > sum(1 for c in closes if c < p)
            if not inside:
                leaked += 1
    # any other raw IIFE text outside script blocks (generic guard)
    generic = 0
    for m in re.finditer(r"\(function\(\)\{", s):
        p = m.start()
        inside = sum(1 for o in opens if o < p) > sum(1 for c in closes if c < p)
        if not inside:
            generic += 1
    return leaked, generic, len(opens), len(closes)


def main():
    args = sys.argv[1:]
    files = sorted(glob.glob(args[0])) if args else sorted(
        glob.glob("*/*.html") + glob.glob("*.html") + glob.glob("*/*/*.html"))
    bad = 0
    for fn in files:
        leaked, generic, no, nc = census(fn)
        if leaked or generic or no != nc:
            print(f"LEAK {fn}: raTwrapGo-outside-script={leaked} raw-IIFE-outside-script={generic} "
                  f"script-open={no} script-close={nc}")
            bad += 1
    print(f"censused {len(files)} files; leaked-js files: {bad}")
    return 1 if bad else 0


if __name__ == "__main__":
    sys.exit(main())