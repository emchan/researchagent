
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

## 2026-12-11 13:15 CST — directive

- Source: researchagent-podman.sh --directive (host atc@MagicNUC, branch draft, image localhost/researchagent-dev:latest, model lmstudio-nimo/qwen/qwen4-35b-a3b)
- Status: pending — goal mode (max 3 attempts). The container agent appends timestamped progress and finishes with a "- Status: COMPLETE" or "- Status: BLOCKED" entry below (append only).
- Constraints: do not push to GitHub or any remote and do not merge branches for publication; leave changes uncommitted in the working tree for an external reviewer to inspect and push.

Directive:
> Update again: re-execute /content/README.md now that the MoE-SSD topic notes and UVM/HMM memory-management coverage have landed — verify repository state against the README (Projects table, Cross-project map, How it works, Crosscutting conventions, including the new isa-sage row, executive summary, GitHub project links, and back-link directive) and re-run the Publishing (GitHub Pages/Jekyll) checklist steps 1-4 that can be verified locally (Liquid scan of all tracked Markdown, regenerate root index with build_index.py and any applicable generators, check the staged/working set for junk, render-check main pages with researchagent-check-html). Fix anything the README requires that is currently wrong, record timestamped progress and a final completion entry in PROGRESS.md, and do not push (external reviewer pushes).


## 2026-12-11 19:18 UTC — progress (container agent, directive of 13:15 CST: re-execute README after MoE-SSD + UVM/HMM landed)

- Started re-executing README.md requirements: HEAD is 144684f (MoE SSD-streaming notes + UVM/HMM coverage); working tree clean except this PROGRESS.md file. Verifying Projects table, Cross-project map, How it works, Crosscutting conventions, then Publishing checklist steps 1-4 + render check.

## 2026-12-11 19:48 UTC — completion: README re-executed after MoE-SSD + UVM/HMM landed; back-link gap fixed; all checks pass

- Status: COMPLETE. No blockers. Nothing pushed; all changes left uncommitted in the working tree (branch draft, HEAD 144684f) for the external reviewer.
- Repo state vs root README (all consistent; scripted verification, 0 failures):
  - Projects table: 8 rows 1:1 with the 8 subproject dirs; every row's README link resolves; isa-sage row present with correct cross-links (tensorverify, aihw, hwaccel); tensorverify row cross-links isa-sage (bidirectional).
  - Cross-project map: root index.html (build_index.py regenerated byte-identical) carries all 8 projects; executive summary opens the page with 8 GitHub tree links (tree/main/<project>, matching origin emchan/researchagent) — 0 checked-in-output links in the exec segment; isa-sage card present.
  - How it works: 7/8 subprojects have a folder-root index.html report copy; isa-sage has none because its report does not exist yet (isa-sage/PROGRESS.md: TODO) — the README rule is conditional on a generated report, so this is correct, not a gap.
  - Crosscutting conventions: all 3 REPORTING.md#anchor targets referenced from the root README exist as headings; all 8 subproject READMEs reference REPORTING.md; back-link directive implemented (see fix below); executive-summary directive implemented.
- FIX 1 (back-link directive gap): the 31 hwaccel/static-analysis/*/index.html per-platform pages carried no main-report back-link (REPORTING.md requires every subpage to carry one, "emitted by the generator by default"; earlier back-link work covered only the make_findings_html.py mirrors). Fixed at the generator: hwaccel/helpers/make_sa_html.py now emits a depth-relative "<- Back to main report" header link (../../index.html) + .backlink CSS, matching the reference implementation; all 31 pages regenerated (each +4/-1 lines: back-link + CSS only). Back-link audit now clean: 77/77 reader-facing hwaccel subpages carry a depth-correct main-report back-link.
  - Deliberate exclusion: hwaccel/docs/.infographic/panel_b.html — a screenshot intermediate (headless-Chromium renders it to hm.png for the infographic), not a reader-facing page; a visible back-link would contaminate the captured PNG. Left without a back-link by design.
- FIX 2 (pre-existing 375px overflow on the static-analysis pages): researchagent-check-html flagged horizontal overflow at 375px on all 31 pages (verified pre-existing at HEAD, not caused by the back-link change). Root cause: long unbreakable plain-text tokens (e.g. a 40-char git SHA, a 78-char "====" run) in <li> prose don't wrap. Fixed in make_sa_html.py with the same convention the main report uses (.doc{overflow-wrap:anywhere} + pre reset): body{overflow-wrap:anywhere}, pre/pre code{overflow-wrap:normal}. All 31 pages regenerated; checker now passes all 31 at 375px and 1600px (0 FAILs).
- Publishing checklist steps 1-4 (locally verifiable):
  - Step 1 Liquid scan: 251 tracked Markdown files; 4 contain Liquid tag/brace sequences (README.md, hwaccel/PROGRESS.md, hwaccel/docs/snippets.md, tensorverify/PROGRESS.md) — every hit balanced inside raw blocks (raw/endraw 1:1 per file). Same 4 files as the previous run; no new hits from the MoE-SSD/UVM commit or this session's edits.
  - Step 2 escaping: nothing to escape — no lone/unbalanced sequences.
  - Step 3 regeneration: build_index.py -> root index.html byte-identical; make_findings_html.py and make_static_html.py -> zero output diff (generators in sync with checked-in output); make_sa_html.py -> intentional changes only (back-link + overflow CSS). No unexpected .html changes anywhere in the working tree.
  - Step 4 junk check: staged set empty; 0 untracked files; 0 tracked symlinks; hwaccel/docs/static-analysis.html untracked + gitignored as documented; session-*.json and __pycache__ gitignored.
- Render check (researchagent-check-html, 375px + 1600px): 8 main entry pages (root index + 7 subproject index/report copies) pass, exit 0; all 31 static-analysis pages pass after FIX 2.
- Working tree changes for the reviewer: PROGRESS.md (this log), hwaccel/helpers/make_sa_html.py (back-link + overflow-wrap CSS), 31x hwaccel/static-analysis/*/index.html (regenerated: +back-link, +CSS fix). Nothing else modified; nothing committed; nothing pushed.
- Step 5 (push + watch Pages build) intentionally NOT done per directive: external reviewer pushes.

- Status: COMPLETE

## 2026-12-11 19:52 UTC — addendum (observation for the external reviewer)

- Observed via git reflog: refs/remotes/origin/draft was updated "by push" to 144684f (the MoE-SSD/UVM commit, authored 19:13:51 UTC) — i.e. an external process pushed the committed state before this agent session began. The container agent performed NO pushes and NO commits; its 33-file change set (this log, make_sa_html.py, 31 static-analysis pages) is uncommitted in the working tree, per directive.
- Status marker unchanged: the completion entry above stands.

- Status: COMPLETE

## 2026-12-11 19:58 UTC — addendum 2: concurrent external convention change verified (Projects table + exec summary now use published Pages URLs)

- Observed mid-session (19:52:45 UTC): an external process edited README.md, REPORTING.md, build_index.py, and index.html consistently — the Projects-table project-name links changed from relative repo paths (applications/README.md) to published Pages URLs (https://emchan.github.io/researchagent/<slug>/), and the executive-summary convention changed accordingly (README Crosscutting conventions bullet + REPORTING.md Repository-level index now specify published-page links; build_index.py exec items now use project.published_url; index.html regenerated with the 8 published-URL exec links).
- Verified against the new state: build_index.py re-run leaves index.html with only that one external change (generator in sync); scripted README verification passes 8/8 (Projects table 8 rows 1:1 with dirs, every table link resolves as a matching Pages slug; exec summary covers all 8 projects; REPORTING.md anchor targets exist; Liquid scan of 251 tracked Markdown unchanged at 4 balanced files); researchagent-check-html passes index.html + hwaccel/index.html at 375px/1600px; back-link audit clean (77/77 reader-facing hwaccel subpages, panel_b.html screenshot intermediate excluded by design).
- Observations for the external reviewer (not defects, not changed by this agent):
  - The isa-sage exec-summary link (…/isa-sage/) will 404 until the isa-sage report is generated and copied to isa-sage/index.html — expected: isa-sage/PROGRESS.md marks the report TODO, and the README's How-it-works folder-copy rule is conditional on a generated report.
  - Absolute Pages URLs in the Projects table break on forks/mirrors (a concern raised in review-2026-12-11-root-readme.md); the external edit made this the deliberate convention (REPORTING.md wording updated to match). Left as the external process set it.
- Final working-tree change set (all uncommitted, nothing pushed by this agent): PROGRESS.md (this log), hwaccel/helpers/make_sa_html.py (back-link + overflow-wrap CSS), 31x hwaccel/static-analysis/*/index.html (regenerated), plus the external process's README.md / REPORTING.md / build_index.py / index.html edits.

- Status: COMPLETE

## 2026-12-11 CST — follow-up 6: top-level TOC links made relative

Per user instruction: executive-summary links in the generated root index and the
Projects-table project links in this README now use relative paths (`<slug>/`) instead of
absolute https://emchan.github.io/researchagent/<slug>/ URLs (superseding the previous
published-URL convention; relative links resolve identically on Pages, GitHub, forks, and
local serving). REPORTING.md Repository-level index + README Crosscutting bullet updated
to match. Per-project card "GitHub project" links unchanged. Verified: 8/8 relative exec
links (0 absolute emchan/github in exec segment), 8/8 relative README project links,
parser audit clean, in-container checker passes index.html. Nothing pushed.

## 2026-12-11 CST — follow-up 7: exec-summary links relative; back-links tested + book assemble rebasing

- Top-level TOC links are relative (<slug>/) in root index exec summary + README Projects
  table (superseding absolute Pages URLs); REPORTING/README directive wording updated.
  Per-project card GitHub links unchanged.
- Back-link directive strengthened in root README Crosscutting conventions ("and test for
  it") + Publishing step 3 now requires back-link verification after regeneration.
- Agentic book: assemble.py rebases standalone chapter ../index.html back-links to
  in-book #main and re-applies table wrapping by construction; book regenerated clean.
- ISA Sage completion run launched separately via podman directive (see entries below).
