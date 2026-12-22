# BACKLOG — remaining user-requested work

Open user-requested tasks live here. When an entry closes, move its record into the
owning subproject's `README.md` under `## Steering — user directives (append-only)`
and delete it from this file. Standing-coverage requests (textbook CPU MIPS/RISC-V
chapter, open-source GPU Vortex chapter, cross-ISA comparison) are recorded in
`academy/README.md` and `isagent/README.md` Steering sections and indexed in the
root `README.md` backlog table; they are covered, not open, so they do not appear
here. Future iterations: work this file to empty before declaring any wave COMPLETE.

## Open

### B1 — table cells wrap more than 2 lines (repo-wide)

- Requested by user: table cells must stop wrapping; widen columns / make tables
  scroll with a frozen first column instead of wrapping text.
- Current state: `researchagent-check-html` reports this class as WARN only; the
  per-table column widening / min-width floor fix has not been applied.
- Acceptance: 0 WARN of this class on every published main, or an honest per-table
  disposition recorded in the wrap census (see `REPORTING.md` doubleagent pass).

### B2 — isagent `[not-checked]` cell audit

- Queued by user 2026-12-16 (directive lived only in `/tmp/opencode/`, ephemeral;
  persisted here so it survives): census found 161 literal `[not-checked]` cells
  (sources/02-master-table 60, 06 23, 11 16, 10 13, 03 10, 09 10).
- Acceptance: resolve cells against primary vendor documentation → `[verified]`;
  re-census before/after into `isagent/PROGRESS.md`; regenerate isagent HTML;
  gate 0 FAIL.

### B3 — isagent sidebar mode shows two navs (cosmetic)

- Probe 2026-12-19: two visible `<nav>` elements (tab button bar plus a
  backlink/quick-nav row). Redundant in sidebar-only layout; needs a
  page-specific CSS tweak. Low priority.

### B4 — process: container doubleagent never completes

- The container doubleagent cycle (context-guard/timeout) has never completed;
  host self-audit has substituted for it. Full doubleagent/census + screenshot
  pack outstanding. Decide: bound the container step or keep host self-audit and
  say so in `REPORTING.md`.

## Closed (records in Steering sections)

- 2026-12-19 — inbound link to `SPIR-V-port-summary.html` from the tensorverify
  main: remote already carried one after the history rewrite; local duplicate
  sentence removed, link confirmed live at
  `<PUBLISHED_ROOT>/tensorverify/SPIR-V-port-summary.html`.
- 2026-12-16 — academy worked collectives examples (MoE dispatch/combine +
  all-to-all, TP, reduce-scatter): done, `academy/sources/08`.
- 2026-12-18 — disruptive deepening wave (18 topics): done, see
  `disruptive/PROGRESS.md`.
- 2026-12-19 — agentic Ch 7b/7c sovereign-infrastructure chapters: done in
  worktree, awaiting commit.