#!/bin/sh
# One-time setup for a new clone/machine: enable this repo's git hooks.
#
# The pre-commit hook (.githooks/pre-commit) enforces the publication policy
# (README.md: commits only to `draft`; direct commits to `main` are blocked
# pending explicit user review) and runs the Jekyll/Liquid build check.
# Git has no versioned-config mechanism, so core.hooksPath must be set once
# per clone — that is what this script does.
#
# Usage (from anywhere inside the repo):
#   ./setup.sh                    # Linux / macOS / Git Bash
#   powershell -File setup.ps1    # Windows PowerShell
set -e
cd "$(git rev-parse --show-toplevel)"
git config core.hooksPath .githooks
chmod +x .githooks/pre-commit setup.sh 2>/dev/null || true
echo "Enabled: core.hooksPath = $(git config --get core.hooksPath)"
echo "Hook:    .githooks/pre-commit"
echo "         - blocks commits while on 'main' (bypass: RESEARCHAGENT_ALLOW_MAIN=1 git commit ...)"
echo "         - blocks Jekyll/Liquid build breakers"
echo "Done. Verify with: git commit --allow-empty -m probe  (must fail on 'main')"
