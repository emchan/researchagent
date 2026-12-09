# hwaccel — progress log

Checkpoint log per REPORTING.md. Snapshot: 2026-12-08/09. New tasks from user commit b41f0ae
("docs: add research analysis tasks"): steps 13 (backend snippet atlas → `snippets.md` + Snippets
tab), 14 (fused-kernel study → snippets.md section), 15 (broad per-project static analysis →
`static-analysis/PROJECT/` + `docs/static-analysis.md` + Static analysis tab). Plus
agentic-ecosystem Ch 9 optimization-targets analysis + `Ch 9 / Optimization-targets table`.

## Pre-existing state (verified)

- `findings.db`: 686 rows, 32 projects, 25 backend values.
- `git-repos` symlink → /mnt/f/git-repos: 44 entries (32 repos + logs/scripts).
- `helpers/make_findings_html.py` runs clean: index.html 2,994 KB, 7 doc panels, exec summary
  (23 kernel families × 14 backends, 19 vendor SWOT blocks).
- Docs present: kernels.md (689 L), findings.md (5,493 L), callgraph.md (233 L), collectives.md,
  drivers.md, authors.md, dependencies.md, academy.md + academy/*.svg, infographic.png/svg,
  software/*.md (32), *.html mirrors.

## New-task status

| Task | Output | Status |
|---|---|---|
| 13. Backend snippet atlas | `snippets.md` + `docs/snippets.html` + Snippets tab | pending |
| 14. Fused kernels | `snippets.md` section "Fused kernels" + fused-vs-unfused analysis | pending |
| 15. Static analysis | `static-analysis/PROJECT/` trees + `docs/static-analysis.md` + `.html` + tab | pending |
| agentic-ecosystem Ch 9 | optimization-targets analysis + `Ch 9 / Optimization-targets table` in book | pending |

## Execution notes

- Subagent cap 3 concurrent (REPORTING.md). Tasks 13+14 share `snippets.md` (one owner).
- Task 15 split: static-analysis tooling availability probe first, then per-project scans.
- All snippet/finding claims must carry: project, file, revision, URL, access date, evidence tags;
  `no snippet found` / `not checked` / `unverified` recorded honestly; no invented snippets.
