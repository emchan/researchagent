
## 2026-12-11 01:09 CST — directive

- Source: researchagent-podman.sh --directive (host atc@MagicNUC, branch draft, image localhost/researchagent-dev:latest, model lmstudio-nimo/qwen/qwen4-35b-a3b)
- Status: pending — the container agent appends timestamped progress and a final completion entry below (append only).

Directive:
> Review the whole article for structure, flow and duplication, suggest any changes needed


## 2026-12-11 01:11 CST — directive

- Source: researchagent-podman.sh --directive (host atc@MagicNUC, branch draft, image localhost/researchagent-dev:latest, model lmstudio-nimo/qwen/qwen4-35b-a3b)
- Status: pending — the container agent appends timestamped progress and a final completion entry below (append only).

Directive:
> Review the whole article for structure, flow and duplication, suggest any changes needed


## 2026-12-11 01:21 CST — progress (container agent, directive of 01:09/01:11 CST)

- Started review of "the whole article" for structure, flow and duplication.
- Interpretation: the directive names no file; "the article" is read as the repository's
  front-page document, /content/README.md (root, same directory as PROGRESS.md, the document
  a reader meets first). REPORTING.md is reviewed as its tightly-coupled companion because the
  README's "Crosscutting conventions" section restates it. Other candidates (the assembled
  agentic-ecosystem "research article" HTML, tensorverify findings HTML) are noted in the
  completion entry; re-issue the directive with an explicit path if one of those was meant.

## 2026-12-11 01:29 CST — completion: root README.md review (structure, flow, duplication)

- Status: COMPLETE. No blockers.
- Deliverable: review-2026-12-11-root-readme.md (new, untracked). README.md itself was NOT
  modified — the directive asked for suggestions, so changes are proposed only.
- Scope caveat: the directive named no file; "the article" was interpreted as the root README.md
  (with REPORTING.md as its coupled companion). If the agentic-ecosystem assembled article or the
  tensorverify findings HTML was meant, re-issue with an explicit path.
- Findings summary (details + prioritization in the review file):
  - Duplication: the two global directives (figure sizing/numbering; N/A placeholders) are stated
    in full in both README.md and REPORTING.md; the ownership mapping exists twice (Projects table
    "Boundaries" column vs Cross-project-map bullet list); "prompts live in each README" stated
    twice; intro vs Purpose restate the same idea.
  - Structure: Crosscutting conventions is an H3 holding global policy; About the prompts
    undersells the AI-generated WARNING; table Focus cells are dense; absolute Pages URLs break on
    forks; LICENSE unmentioned.
  - Flow: reading order is sound; two index.html concepts need one clarifying clause.
  - Verified clean: Liquid/Jekyll safety of all tracked Markdown; every subproject README links to
    REPORTING.md (REPORTING.md's claim holds); all root-README cross-links resolve.
- Subproject-level repetition of shared scaffolding pointers is policy-sanctioned and consistent
  across all seven subprojects; only the root README is the outlier. Left as-is deliberately.

## 2026-12-11 CST — follow-up: review suggestions applied + HTML audit clean

- Root README.md: all review suggestions applied (see review-2026-12-11-root-readme.md).
- HTML audit (all 262 tracked files): main entry pages (root index + every subproject
  index/report) — 0 duplicate ids, 0 unresolved anchors, 0 tag errors, 0 broken local links.
  Generator link-rebasing fixed mirrors + static-analysis pages (332 -> 4 remaining bad
  links, all archival/stale artifacts). Details in hwaccel/PROGRESS.md 2026-12-11 entry.

## 2026-12-11 CST — follow-up 2: Playwright in container; last HTML links + mobile overflow fixed

- researchagent-podman.sh image now bundles Playwright + Chromium and a
  `researchagent-check-html` render checker (see hwaccel/PROGRESS.md 2026-12-11 entry).
- Last flagged bad links fixed (stale compose.html removed, seaglass README link, mirror
  code-span link existence guard). Narrow-viewport (375px) table/prose overflow fixed in all
  main reports (contained table scroll wrappers + overflow-wrap). All main entry pages pass
  the in-container checker at 375px and 1600px.

## 2026-12-11 CST — follow-up 3: ISA Sage subproject added; subpage back-link directive

- New subproject `isa-sage/` (ISA Sage): README task definition (master ISA component
  table across CPU/GPU/ASIC, per-instruction cheat sheets by family/version, cross-ISA
  equivalents, cross-linked both ways with tensorverify) + PROGRESS tracker (TODO, no
  report yet). Root README Projects table/flow/map updated; build_index.py registers
  isa-sage and root index.html regenerated (8 projects).
- REPORTING.md: new directive — every subpage/mirror must back-link to the main report
  page at its own depth (+ review-checklist item); noted in root README Crosscutting
  conventions; implemented in hwaccel mirrors (depth-relative back-links, audit-clean).

## 2026-12-11 CST — follow-up 4: goal-mode directive verified; top-level executive summary + GitHub project links

- researchagent-podman.sh directive mode is now goal mode: persistent-goal prompts
  (persist through obstacles; stop early only for absolute blockers), bounded host-side
  continuation attempts (--directive-attempts, default 3) keyed on the agent's
  "- Status: COMPLETE/BLOCKED" PROGRESS.md entry, and explicit no-push instructions in
  both prompts and the recorded directive (external reviewer pushes; changes stay
  uncommitted). Stub-podman verified: complete-once, fail-fail-complete,
  blocked-stops, attempts=1-no-marker exits 1 (fixed), invalid attempts rejected,
  TUI/interactive unchanged.
- Top-level executive summary directive added (REPORTING.md Repository-level index +
  root README Crosscutting conventions) and implemented in build_index.py: root
  index.html opens with an Executive summary — clear GitHub source-tree link + one-line
  description per subproject (all 8, generator-maintained ONELINE table). Per-project
  cards now link "GitHub project" (tree URL) instead of "Checked-in generated output".
  Verified: 8 exec links in order, 0 checked-in-output links remain, parser audit and
  in-container checker clean on index.html. Nothing pushed (per directive above).
