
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

## 2026-12-11 12:28 CST — directive

- Source: researchagent-podman.sh --directive (host atc@MagicNUC, branch draft, image localhost/researchagent-dev:latest, model lmstudio-nimo/qwen/qwen4-35b-a3b)
- Status: pending — goal mode (max 3 attempts). The container agent appends timestamped progress and finishes with a "- Status: COMPLETE" or "- Status: BLOCKED" entry below (append only).
- Constraints: do not push to GitHub or any remote and do not merge branches for publication; leave changes uncommitted in the working tree for an external reviewer to inspect and push.

Directive:
> Execute /content/README.md (attached root README): carry out everything it requires that is not already done — verify the repository state against the README (Projects table, Cross-project map, How it works, Crosscutting conventions) and run the Publishing (GitHub Pages/Jekyll) checklist steps 1-4 that can be verified locally (Liquid scan of all tracked Markdown, regenerate root index with build_index.py and any applicable generators, check the staged/working set for junk). Fix anything the README requires that is currently wrong, record timestamped progress and a final completion entry in PROGRESS.md, and do not push (external reviewer pushes).


## 2026-12-11 18:29 UTC — progress (container agent, directive of 12:28 CST)

- Started executing README.md requirements: verifying repo state against README (Projects table, Cross-project map, How it works, Crosscutting conventions) and running Publishing checklist steps 1-4 locally.

## 2026-12-11 18:48 UTC — completion: README requirements verified; Publishing checklist steps 1-4 pass locally

- Status: COMPLETE. No blockers. Nothing pushed; all changes left uncommitted in the working tree (branch draft) for the external reviewer.
- Repo state vs root README (all consistent):
  - Projects table: 8 rows match the 8 subproject directories 1:1 (applications, disruptive, llm, aihw, hwaccel, tensorverify, isa-sage, agentic-ecosystem); every row's README link and every cross-reference link resolves (scripted check: 0 missing targets).
  - Cross-project map: root index.html (regenerated, byte-identical) carries all 8 projects with GitHub tree links, published URLs, and outlines; isa-sage outline extracts its 7 numbered procedure items. Executive summary present with one GitHub tree link per project.
  - How it works: 7/8 subprojects have a folder-root index.html report copy; isa-sage has none because its report does not exist yet (isa-sage/PROGRESS.md: TODO) — the README rule is conditional on a generated report, so this is correct, not a gap.
  - Crosscutting conventions: all three REPORTING.md anchor targets referenced from the root README exist as headings (Output and document structure, Repository-level index, Figures/charts/tables/infographics); all 8 subproject READMEs link REPORTING.md.
- Publishing checklist (steps 1-4, locally verifiable):
  - Step 1 Liquid scan: only 4 tracked Markdown files contain the tag/brace sequences (README.md, hwaccel/PROGRESS.md, hwaccel/docs/snippets.md, tensorverify/PROGRESS.md); every hit is inside a balanced single raw block per file (raw/endraw counts 1:1 in each). The hwaccel/git-repos hits are from untracked, gitignored upstream clones (0 tracked files) and never reach Jekyll.
  - Step 2 escaping: nothing to escape — no lone/unbalanced sequences in any tracked Markdown.
  - Step 3 regeneration: build_index.py run twice (before and after the concurrent external edits below) — root index.html byte-identical both times; make_findings_html.py, make_sa_html.py, make_static_html.py all run clean with zero HTML output diffs (git status shows no .html changes). Generators are in sync with checked-in output.
  - Step 4 junk check: staged set empty; no untracked files, no symlinks in the working set; hwaccel/docs/static-analysis.html untracked + gitignored as documented; no session dumps tracked.
- Render check: researchagent-check-html passes all 8 main entry pages at 375px and 1600px (exit 0).
- Observation (not junk, left untouched): an external process edited 5 files mid-session at 18:39 UTC (disruptive/README.md, disruptive/PROGRESS.md, hwaccel/README.md, hwaccel/PROGRESS.md, llm/README.md) — additive topic-watch entries for SSD-streamed MoE inference (+49 lines, 0 deletions). Verified these do not alter generator output (root index identical after re-run) and introduce no Liquid syntax. External reviewer to reconcile with their own edits before pushing.
- Step 5 (push + watch Pages build) is intentionally NOT done per directive: external reviewer pushes.

- Status: COMPLETE

## 2026-12-11 CST — follow-up 5: NVIDIA UVM + AMD/Linux HMM coverage completed

Verified existing coverage (aihw strong; hwaccel thin) and filled the gaps at their
canonical homes: hwaccel drivers.md UVM/HMM mechanism section + dispatch §3.4
memory-stage variants (source-backed: amdgpu_hmm.c/hmm core in linux clone;
UVM kernel internals marked vendor-doc-only), tensorverify cross-ref bullet,
isa-sage memory-ops scoping note. Regenerated hwaccel HTML; audit + in-container
checker clean. Nothing pushed.
