# Review: root README.md — structure, flow, duplication

Date: 2026-12-11 (CST). Reviewer: container agent (Qwen4 35B A3B via researchagent directive mode).

Scope note: the directive said "the whole article" without naming a file. This review covers
`README.md` (the repository front page, the document a reader meets first), with `REPORTING.md`
treated as its tightly-coupled companion because the README restates it. If a different document
was meant (e.g. the assembled agentic-ecosystem "research article" HTML or the tensorverify
findings HTML), re-issue the directive with an explicit path.

## Overall assessment

The README is well-organized as a front page: purpose → project inventory → cross-project map →
mechanics → publishing → prompt provenance. The top-down reading order is good, the Projects
table order matches the suggested research flow, and all cross-references resolve. The main
issues are duplication (the same global-directive text living in two or three places, and the
ownership mapping expressed twice in two shapes) plus a few section-boundary awkwardnesses.
Nothing here is broken; the suggestions are editorial.

## Structure

1. **`### Crosscutting conventions` is an H3 holding global policy.** It sits under
   `## How it works` but contains the two global directives (figure sizing/numbering; N/A
   placeholders) that apply to every generated report, not just to the "how it works" mechanics.
   Its full text also lives in REPORTING.md, so the same rules exist in three places once the
   subproject READMEs are counted.
   *Suggestion:* reduce the section to a pointer plus the locally-added facts only (reference
   implementation: the hwaccel dispatch swimlane; the narrow/wide viewport verification), and let
   REPORTING.md own the rule text. This also resolves the README-vs-REPORTING.md duplication
   (see Duplication D1/D2) and matches the README's own stated policy that "repeated wording
   should not mean repeated ownership."

2. **`## About the prompts` undersells its content.** It is three lines of provenance plus the
   AI-generated WARNING blockquote — the disclaimer applies to every generated page in the repo,
   so it is broader than "the prompts."
   *Suggestion:* rename to "About the prompts and generated content," or move the WARNING up next
   to Purpose as a top-of-page caveat. Either is fine; current placement is not wrong.

3. **The Projects table's "Boundaries and cross-references" column duplicates the
   "Cross-project map" bullet list.** Both express the same topic→canonical-home mapping, once
   per project and once per topic, for the same six shared topics (applications, disruptive,
   llm, aihw, hwaccel, tensorverify, agentic-ecosystem). The Focus cells are also very dense
   (the applications row lists ~12 topics inline).
   *Suggestion:* keep the bullet list (topic→home is the canonical form the repo policy asks
   for) and reduce the table column to sibling-project links only, or drop the column entirely.
   The table becomes scannable and one full mapping disappears. If the column is kept, its text
   should stop restating topic ownership and carry only the links.

4. **Absolute GitHub Pages URLs in the table** (`https://emchan.github.io/researchagent/...`)
   break on forks or mirrors. Relative links (`applications/README.md`) render fine on GitHub and
   survive relocation. Minor; optional.

5. **LICENSE is not mentioned** anywhere in the README although the file exists. One line in
   "About the prompts" or the footer would make it discoverable. Minor.

## Flow

1. **Intro paragraph vs `## Purpose`** state the same idea twice ("test how well AI agents can
   investigate..." vs "probe the current limits of agentic deep research..."). The intro sentence
   is arguably the better one. *Suggestion:* merge — keep one statement; if both are kept, make
   Purpose carry the research questions and the intro only the hook. Minor.

2. **"Prompts live in each subproject README" is stated twice** — once in `## How it works`
   ("Each subproject contains its own README.md that defines the research task and expected
   deliverables") and again in `## About the prompts` ("Prompts live in the README.md of each
   project"). *Suggestion:* state it once; the provenance sentence ("human-written and
   AI-edited") can join the How-it-works paragraph.

3. **Two different `index.html` concepts appear in adjacent sections without being
   distinguished:** the root generated index (Cross-project map, built by `build_index.py`) and
   each subproject's published-report copy (How it works). A first-time reader can conflate
   them. *Suggestion:* one clarifying clause where the second is introduced, e.g. "distinct from
   the root `index.html`, which `build_index.py` generates."

4. **The publishing procedure is good but generator-list specific.** Step 3 names current
   helper scripts; a future subproject would need root-README table + index regeneration steps
   added. *Suggestion (optional, out of strict scope):* a short "adding a subproject" checklist.

5. The overall section order (what → inventory → map → mechanics → operations → provenance) is
   sound. No reordering recommended.

## Duplication

- **D1. Figure directive (responsive sizing, per-section numbering, infographic index).**
  Full text in README.md (Crosscutting conventions) AND REPORTING.md ("Responsive sizing",
  "Captions and numbering"), and echoed in subproject READMEs. The subproject echoes are
  policy-sanctioned (REPORTING.md explicitly allows crosscutting repetition); the README copy is
  not needed because the README already links to the canonical text two lines above it.
  *Suggestion:* replace the README's full restatement with a one-sentence rule + link (see
  Structure 1).

- **D2. N/A directive.** Same pattern: README.md vs REPORTING.md ("No blank combinations").
  *Suggestion:* same fix — README keeps the rule name + reference-implementation pointer only.

- **D3. Ownership mapping twice** (table column vs bullet list). See Structure 3.

- **D4. "Prompts live in each README" twice.** See Flow 2.

- **D5. Purpose vs intro.** See Flow 1. Minor.

- **Not defects (policy-sanctioned repetition, verified consistent):** all seven subproject
  READMEs link to REPORTING.md and repeat only pointers/local additions — exactly the pattern
  REPORTING.md prescribes ("keep repetition only where it is truly crosscutting or adds a local
  requirement"). The root README's two global directives are the outlier; fixing D1/D2 brings it
  in line. REPORTING.md's "Review checklist" intentionally restates earlier sections; leave it.

## Checks performed during this review

- Liquid/Jekyll safety of every tracked Markdown file (the repo's own publishing rule): clean.
  README.md and hwaccel/PROGRESS.md hits are inside raw blocks or deliberate literals;
  tensorverify/PROGRESS.md's hit is a raw-wrapped literal; hwaccel/git-repos hits are
  gitignored clones and never reach Jekyll. No action needed.
- REPORTING.md's claim "every subproject README links here": verified true for all seven
  subprojects (llm/README.md included).
- All subproject README links referenced from the root README resolve to existing files.
- The Projects table order matches the "Suggested flow" paragraph; no contradiction found.

## Prioritized suggestions

1. (High) Trim README's two global directives to one-sentence rules + links to REPORTING.md;
   demote or repoint the `### Crosscutting conventions` H3. Removes the largest duplication block
   and enforces the repo's own single-home policy.
2. (High) Resolve the double ownership mapping: keep the topic→home bullet list as canonical,
   reduce the table's Boundaries column to links (or drop it).
3. (Medium) Merge the duplicated "prompts live in each README" statements; merge or differentiate
   intro vs Purpose.
4. (Low) Clarify the two index.html concepts; consider relative links in the table; mention
   LICENSE; possibly rename "About the prompts."

No content was changed in this review; the directive asked for suggestions only.
