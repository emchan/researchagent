# PORT-NOTES — mirror main's targeted fixes on draft (2026-12-29)

Directive (verbatim, 2026-12-29): **"make sure the draft branch has a directive
or notes to make the same fixes"** — captured per directive 10 of DIRECTIVE.md.

Context: under the publication policy, `main` receives only reviewed, targeted
fixes (no draft merge). Main commit `e9d602b` landed the first three; a
full-site audit on 2026-12-29 found the remaining defects listed below. The
same fixes must be made here on draft (adapting to draft's own generators and
content, which have diverged). Draft's standing rules still apply: gate
`researchagent-check-html --widths 375,1600` at 0 FAIL before each commit;
markdown-leak root causes patched at renderer level, never by hand-editing
shipped HTML; regenerate every page affected by a generator change; run
generators with `PYTHONUTF8=1` and LF-normalize output HTML.

Status legend — `[DRAFT-BROKEN]` = verified broken on draft at 07053a7;
`[DRAFT-OK]` = already fixed here, verify only; `[VERIFY]` = depends on draft
content, check before fixing. Line numbers are as of main `e9d602b` /
draft `07053a7` and may drift; match on the pattern, not the number.

---

## 1. Broken internal links

**1a. agentic-ecosystem concept-map cards → wrong page.** `[DRAFT-BROKEN]`
- Defect: `agentic-ecosystem/index.html` card hrefs `href="../index.html#chN"`
  (46 on draft, 18 on main) resolve to the **root** index, which has **no**
  `ch*`/`appE` anchors (verified: 0 on both branches) → every "click any node
  to jump" card dead-ends at the top of the root page.
- Fix: in the assembled output these must be same-page anchors `href="#chN"`
  (the agentic page itself carries `ch2`–`ch29` + `appE`).
- Root cause / correct fix point: the cards originate in
  `agentic-ecosystem/chapters/part1.html`, where `../index.html#chN` is
  *correct* (resolves from `chapters/` to the agentic index). `assemble.py`
  inlines the chapter into `agentic-ecosystem/index.html`, where the same href
  becomes wrong. Add a post-assemble rewrite in
  `agentic-ecosystem/rebuild_index.py` (alongside the existing 2a/2b/2c host
  fixes): `href="../index.html#` → `href="#` — then rebuild index.html.
  Do NOT edit the chapter source (it is correct in place); do not touch the
  dated rack archives unless regenerating them anyway.

**1b. applications → TCO calculator dead anchor.** `[DRAFT-BROKEN]`
- Defect: `applications/index.html` links
  `../agentic-ecosystem/index.html#tco-calc` (1 on both branches); the agentic
  page has no `tco-calc` id — Appendix E (`id="appE"`) is only a "moved to
  agentomics" pointer note.
- Fix: repoint to `../agentomics/tco-calculator.html` (exists on both
  branches; carries `id="tco-calc"`), and drop the stale "agentic-ecosystem"
  qualifier from the link text (calculator now lives in agentomics).

**1c. evolution → academy networking chapter.** `[VERIFY]`
- Defect: `evolution` links to `academy/sources/08-networking-and-collectives.md`
  (main: sources `04-interconnect-evolution.md` ×3, `07-cooptimization-scenarios.md` ×1;
  draft: 4 rendered refs). On main the file was renumbered to
  `09-networking-and-collectives.md` (heading "9. Networking and collectives"),
  so the anchor map in `evolution/helpers/make_evolution_html.py`
  (`academy_anchor_map()`) never matches the stale fn → raw/broken fragment.
- Fix on main: update the source links to `09-networking-and-collectives.md`
  and labels "Ch. 8" → "Ch. 9", then regenerate `evolution/index.html`.
- Fix on draft: draft's academy has **no networking chapter at all**
  (sources = 00–06, 16, 99), so repoint or de-link per draft's own content
  decision — do not copy main's renumbering blindly.

## 2. Bold leaks — greedy `**([^*]+)**` regex

Root cause (all the same): `\*\*([^*]+)\*\*` cannot cross any `*` inside the
bold span, so nested `*italic*` or a literal `*` in `<code>` (e.g.
`<code>/dev/nvidia-uvm*</code>`) makes the match fail and the raw `**…**`
ships. Fix everywhere: non-greedy `\*\*(.+?)\*\*` (safe: single-star content
has no `**` interior; italic pass then converts the inner `*…*`).

| # | File | State |
|---|------|-------|
| 2a | `disruptive/helpers/deepdive_md.py` L22 `BOLD` | `[DRAFT-BROKEN]` (main fixed; 6+ leaks on main → 0) |
| 2b | `hwaccel/helpers/make_findings_html.py` L599 | `[DRAFT-BROKEN]` (3 leaks: nested-em + code `*`) |
| 2c | `appendix/helpers/make_appendix_html.py` L69 | `[DRAFT-BROKEN]` (1 leak, also split-induced — §5c) |
| 2d | `isagent/helpers/make_isa_html.py` L514 `parts = [re.sub(...)` | `[DRAFT-BROKEN]` — note draft L358 path is already non-greedy; fix the L514 path too. Main fixed in `e9d602b` |
| 2e | `build_index.py` L161 | `[DRAFT-BROKEN]` — main fixed in `e9d602b` |
| 2f | `academy/helpers/make_academy_html.py` L69 | `[DRAFT-BROKEN]` — main fixed (nested-em leaks), draft still greedy |
| 2g | `pagegen.py` `_inline` | `[DRAFT-OK]` — already `\*\*(.+?)\*\*`; keep per-project generators aligned with it |

## 3. Italic leaks — literal `*…*` shipping as text

**3a. hwaccel has no italic conversion at all.** `[DRAFT-BROKEN]`
- `make_findings_html.py` `inline()` runs bold (L599) but no `*…*` pass →
  ~90 literal-asterisk leaks on main (`*representative*`, `*origin*`,
  `*Migration Orchestration via Automated Translation*`, …).
- Fix: add after the bold sub:
  `s = re.sub(r"(?<!\*)\*([^*\n]+)\*(?!\*)", r"<em>\1</em>", s)`
- **CAUTION (reason draft's italic wave was previously excluded):** audit
  `hwaccel/docs/*.md` for wildcard asterisks first (`mma.*`, `torch.* and mm.*`
  etc.). A `foo.* bar.*` line matches the naive pattern across the pair and
  produces false `<em>`. If any exist, use the boundary-safe variant
  `\*(?!\s)([^*\n]+?)(?<!\s)\*` (content may not start/end with a space) and
  diff the leak scan before/after.

**3b. isagent italic missing on the `_seg` path.** `[DRAFT-BROKEN]`
- 10 leaks on main (`*lookup*`, `*class*`, `*forms*`, …). draft's `_inline`
  (L360) already has the italic pass — ensure the path that renders these
  prose lines has it too, on both branches.

**3c. appendix takeaways pass-through.** `[DRAFT-BROKEN]`
- `make_appendix_html.py` L200-208 passes raw `<div class="takeaways">`
  blocks through verbatim (no `inline()`), and
  `appendix/sources/10-network-topologies-fat-tree-dragonfly-torus.md`
  contains markdown `*i*` inside the raw HTML → renders literally
  ("NIC \*i\* of every server on rail \*i\*'s").
- Fix at the source: replace `*i*` with `<em>i</em>` in that block (syntax
  fix inside raw HTML, no content change). `inline()` itself is correct here.

## 4. Cross-paragraph bold (isagent)

`[DRAFT-BROKEN]` (4 leaks on main: `**…stays in</p><p>`tensorverify`**`,
`**command</p><p>processor (CP) firmware**`, …)
- Root cause: sources hard-wrap a bold span across a paragraph break, e.g.
  `isagent/sources/01-scope-inventory.md:16` (`…stays in` / next line
  `` `tensorverify`** …`) and `09-intel-gpu-apple-mobile.md:133`
  (`**command` / `processor (CP) firmware**`). The renderer starts a new `<p>`
  and the `**` pair straddles two elements → regex can never match.
- Fix (lowest risk): join the wrapped lines in the source files so each bold
  span lives in one paragraph. Renderer-level paragraph-join is the
  alternative but touches every paragraph boundary — prefer the source fix.

## 5. List-continuation splits (lazy-wrap `<p>` breaks mid-sentence)

Same defect class academy already fixed (academy
`make_academy_html.py` L264-277: collect indented, non-block continuation
lines into the same `<li>`). Symptom on rendered pages:
`</li></ul>` immediately followed by `<p>` starting lowercase/`(`/digit.

- **5a. hwaccel** `[DRAFT-BROKEN]`: `make_findings_html.py` L528-538 list
  loops append one line per `<li>` (draft verified same) → 194 mid-sentence
  splits on main. Port the academy continuation collector (mind nested
  sub-lists/code: only merge indented lines that are not `#`/`|`/```` ``` ````/
  `>`/`<` block starts).
- **5b. disruptive** `[DRAFT-OK]`: `deepdive_md.py` L114/L135 already collect
  wrapped continuations on draft (main too, post-`e9d602b` port scope) —
  verify counts after regeneration (main had 114 mid-sentence splits before
  the renderer fix landed in this wave's scope; re-measure).
- **5c. appendix** `[DRAFT-OK]`: continuation collector present
  (L256+) — the residual 1 bold leak in §2c is a split artifact; re-verify
  after §2 fix.
- **5d. evolution + agentomics**: both reuse the academy renderer
  (`import make_academy_html as acad`) — their splits (main: 25 / 3) are
  stale output. Fix = **regenerate** with the fixed academy renderer, no
  code change. On draft the academy continuation fix already exists (L287),
  so a plain regeneration should clear them — verify with the scan in §6.

## 6. Verification checklist (per branch)

1. Regenerate every page touched by a generator change
   (`PYTHONUTF8=1 python <generator>`, LF-normalize output).
2. Leak scan per page (strip `pre/code/style/script`, strip tags, decode
   entities): `**…**` = 0, cross-paragraph `**…«/p»…**` = 0,
   single-star `*…*` = 0 outside code — compare against baseline so
   wildcard false positives are caught, not shipped.
3. List splits: `</li></ul>\s*<p>` where the `<p>` text starts
   lowercase/`(`/digit → 0 (remaining hits must be genuine blank-line
   paragraphs).
4. Link audit: every `href` on every index page resolves (200) and every
   fragment target id exists — includes §1a–1c.
5. Duplicate ids = 0, console errors = 0, no horizontal overflow
   (`scrollWidth == clientWidth`) at 1041px and 375px.
6. Draft standing rule: `researchagent-check-html --widths 375,1600`
   → 0 FAIL before commit.
