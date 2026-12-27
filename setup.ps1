# One-time setup for a new clone/machine (Windows PowerShell): enable this repo's git hooks.
#
# The pre-commit hook (.githooks/pre-commit) enforces the publication policy
# (README.md: commits only to `draft`; direct commits to `main` are blocked
# pending explicit user review) and runs the Jekyll/Liquid build check.
# Git has no versioned-config mechanism, so core.hooksPath must be set once
# per clone - that is what this script does.
#
# Usage: powershell -File setup.ps1
$root = git rev-parse --show-toplevel
if (-not $root) { Write-Error "Not inside a git repository."; exit 1 }
Set-Location $root
git config core.hooksPath .githooks
Write-Host "Enabled: core.hooksPath = $(git config --get core.hooksPath)"
Write-Host "Hook:    .githooks/pre-commit"
Write-Host "         - blocks commits while on 'main' (bypass: `$env:RESEARCHAGENT_ALLOW_MAIN=1 git commit ...)"
Write-Host "         - blocks Jekyll/Liquid build breakers"
