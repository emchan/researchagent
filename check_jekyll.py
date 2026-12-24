#!/usr/bin/env python3
"""Pre-commit Jekyll/Liquid breaker check for the researchagent Pages site.

GitHub Pages builds with Jekyll, which parses Liquid in every Markdown file and
in every front-matter-bearing HTML file. Two constructs abort that build:

  1. a literal tag-open sequence ("{%") that is not a real Liquid tag and is
     not protected inside a {% raw %}...{% endraw %} block — e.g. inline PTX
     operands like {%0,%1,%2,%3} or a commit subject containing "{%".
  2. an unterminated / unbalanced double-brace output ("{{" without "}}").

Jekyll only Liquid-processes a file when it has front matter (for .html) or is
.md; front-matter-less .html is copied verbatim, so it is skipped here.

Usage:
  check_jekyll.py            # scan git-staged .md/.html (for a pre-commit hook)
  check_jekyll.py FILE ...   # scan the given files

Exit 0 = clean, 1 = breakers found (blocks the commit).
"""
import os
import re
import subprocess
import sys

RAW = re.compile(r"{%\s*raw\s*%}.*?{%\s*endraw\s*%}", re.DOTALL)


def has_front_matter(text: str) -> bool:
    return text.startswith("---")


def scan(path: str) -> list:
    try:
        with open(path, encoding="utf-8", errors="replace") as f:
            text = f.read()
    except OSError:
        return []
    if path.endswith(".html") and not has_front_matter(text):
        return []  # static file: Jekyll copies it verbatim, no Liquid parsing
    stripped = RAW.sub("", text)
    problems = []
    n_tag = stripped.count("{%")
    if n_tag:
        problems.append("%s: %d stray tag-open sequence(s) outside a raw block"
                        % (path, n_tag))
    opens, closes = stripped.count("{{"), stripped.count("}}")
    if opens > closes:
        problems.append("%s: %d unterminated double-brace output opener(s)"
                        % (path, opens - closes))
    return problems


def staged_files() -> list:
    r = subprocess.run(["git", "diff", "--cached", "--name-only", "--diff-filter=ACM"],
                       capture_output=True, text=True)
    return [p for p in r.stdout.splitlines()
            if p.endswith((".md", ".html")) and os.path.exists(p)]


def main(argv) -> int:
    files = staged_files() if len(argv) < 2 else argv[1:]
    problems = []
    for f in files:
        problems.extend(scan(f))
    if problems:
        sys.stderr.write("JEKYLL/LIQUID BREAKERS (would abort the Pages build):\n")
        for p in problems:
            sys.stderr.write("  " + p + "\n")
        return 1
    sys.stdout.write("check_jekyll: %d staged md/html file(s) clean\n" % len(files))
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))