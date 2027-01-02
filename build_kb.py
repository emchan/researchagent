#!/usr/bin/env python3
"""Build the machine-readable knowledge-base exports from the rendered pages.

Emits (all derived from the published HTML — never hand-edited; regenerate
together with the pages after any content change):

  llms.txt                     root agent/crawler entry point
  <slug>/llms.txt              per-project entry point (chapters + anchors)
  <slug>/toc.json              heading tree with stable anchors
  search-index.json            root cross-project search index
  <slug>/tables/*.csv          every rendered table as a CSV dataset
  <slug>/references.bib        numbered reference sections as BibTeX
  <slug>/claims.jsonl          evidence-tagged claims (reported/estimate/
                               unverified/not-checked) with chapter anchors
  kb/graph.json                nodes (projects/chapters/tables/claims/
                               sources) + edges (partOf/linksTo/cites)

Every export carries generated_at + git provenance for parity checks.
"""
import csv
import datetime
import hashlib
import io
import json
import os
import re
import subprocess
import sys
from html import unescape
from pathlib import Path

ROOT = Path(__file__).resolve().parent
sys.path.insert(0, str(ROOT))
from build_index import ONELINE, PROJECTS, PUBLISHED_ROOT  # noqa: E402

TAG_CLASSES = ("reported", "estimate", "unverified", "judgment")


def provenance():
    date = os.environ.get("REPORT_DATE") or datetime.date.today().isoformat()
    try:
        sha = subprocess.run(["git", "rev-parse", "--short", "HEAD"],
                             capture_output=True, text=True, cwd=ROOT).stdout.strip()
    except Exception:
        sha = ""
    return date, sha


def strip_tags(s):
    return re.sub(r"\s+", " ", unescape(re.sub(r"<[^>]+>", "", s))).strip()


def slugify(value):
    value = re.sub(r"[*`_\[\]()]", "", value).strip().lower()
    value = re.sub(r"[^a-z0-9]+", "-", value).strip("-")
    return value or "section"


def enclosing_block(body, pos):
    """Text of the list item / table cell / paragraph containing pos."""
    starts = [body.rfind(t, 0, pos) for t in ("<li>", "<td>", "<p>")]
    start = max(starts)
    if start < 0:
        return ""
    ends = [body.find(t, pos) for t in ("</li>", "</td>", "</p>") if body.find(t, pos) >= 0]
    end = min(ends) if ends else min(pos + 400, len(body))
    return strip_tags(body[start:end])


def parse_page(slug):
    html = (ROOT / slug / "index.html").read_text(encoding="utf-8")
    m = re.search(r"<title>(.*?)</title>", html, re.S)
    title = unescape(m.group(1)).strip() if m else slug
    page = {"slug": slug, "title": title, "sections": [], "tables": [],
            "claims": [], "refs": [], "links": []}

    for sm in re.finditer(r'<section[^>]*\sid="([^"]+)">(.*?)</section>', html, re.S):
        sid, body = sm.group(1), sm.group(2)
        h2 = re.search(r"<h2[^>]*>(.*?)</h2>", body, re.S)
        stitle = re.sub(r"\s*#$", "", strip_tags(h2.group(1))) if h2 else sid
        headings = [(int(lv), re.sub(r"\s*#$", "", strip_tags(tx)))
                    for lv, tx in re.findall(r"<h([3-4])[^>]*>(.*?)</h[3-4]>", body, re.S)]
        pm = re.search(r"<p[^>]*>(.*?)</p>", body, re.S)
        snip = strip_tags(pm.group(1))[:180] if pm else ""
        page["sections"].append({"id": sid, "title": stitle, "headings": headings,
                                 "snippet": snip + ("…" if len(snip) == 180 else "")})

        # tables + caption (preceding <b>Table …</b> or figcap, else heading)
        for tm in re.finditer(r"<table[^>]*>(.*?)</table>", body, re.S):
            rows = []
            for rm in re.finditer(r"<tr[^>]*>(.*?)</tr>", tm.group(1), re.S):
                cells = [strip_tags(c) for c in
                         re.findall(r"<t[dh][^>]*>(.*?)</t[dh]>", rm.group(1), re.S)]
                if cells:
                    rows.append(cells)
            if not rows:
                continue
            before = body[:tm.start()]
            cm = None
            for cm0 in re.finditer(r"<b>\s*((?:Table|Figure)[^<]*)</b>", before):
                cm = cm0
            cap = strip_tags(cm.group(1)) if cm else stitle
            page["tables"].append({"section": sid, "caption": cap, "rows": rows})

        # evidence-tagged claims
        for tm in re.finditer(
                r'<span class="tag tag-(%s)"[^>]*>(.*?)</span>' % "|".join(TAG_CLASSES),
                body, re.S):
            text = enclosing_block(body, tm.start())
            if text:
                page["claims"].append({"section": sid, "heading": stitle,
                                       "class": tm.group(1), "text": text})
        for nm in re.finditer(r"\[not-checked\]", body):
            text = enclosing_block(body, nm.start())
            if text and all(text != c["text"] for c in page["claims"] if c["section"] == sid):
                page["claims"].append({"section": sid, "heading": stitle,
                                       "class": "not-checked", "text": text})

        # cross-links inside this section's body (attributed to this chapter)
        for m in re.finditer(r'href="\.\./([a-z-]+)/index\.html#([^"]+)"', body):
            if m.group(1) != slug:
                page["links"].append({"from_section": sid, "to": m.group(1),
                                      "anchor": m.group(2)})

        # numbered reference sections (own chapter or an inner heading)
        ref_pos = None
        for hm in re.finditer(r"<h[2-4][^>]*>(.*?)</h[2-4]>", body, re.S):
            if re.search(r"references|bibliography|appendix [bc]|\brefs\b|^sources",
                         strip_tags(hm.group(1)), re.I):
                ref_pos = hm.end()
                break
        if ref_pos is None and re.search(
                r"references|bibliography|appendix [bc]|\brefs\b|^sources",
                stitle, re.I):
            ref_pos = 0
        if ref_pos is not None:
            ref_body = body[ref_pos:]
            sec_refs = []
            n = 0
            for rm in re.finditer(r"<tr[^>]*>(.*?)</tr>", ref_body, re.S):
                raw_cells = re.findall(r"<t[dh][^>]*>(.*?)</t[dh]>", rm.group(1), re.S)
                cells = [strip_tags(c) for c in raw_cells]
                if not cells or not "".join(cells).strip():
                    continue
                head = (cells[0] + " " + (cells[1] if len(cells) > 1 else "")).lower()
                if re.fullmatch(r"#|n|no\.?|number", cells[0].strip()) or \
                        re.match(r"(source|reference|citation)", head):
                    continue  # header row
                n += 1
                num = int(cells[0]) if re.fullmatch(r"\d+", cells[0]) else n
                cite = " | ".join(c for c in cells[1:] if c) or cells[0]
                raw = " ".join(raw_cells[1:] if len(raw_cells) > 1 else raw_cells)
                # auto-generated linkify anchors (class="auto") must not change
                # the dedupe key: exclude them, then apply the pre-linkify logic
                raw = re.sub(r'<a class="auto"[^>]*>.*?</a>', "", raw, flags=re.S)
                url = (re.search(r'href="(https?://[^"]+)"', raw)
                       or re.search(r"https?://[^\s<|]+", cite))
                sec_refs.append({
                    "num": num, "text": cite,
                    "url": (url.group(1) if url and url.re.groups
                            else (url.group(0) if url else ""))})
            if not sec_refs:
                for lm in re.finditer(r"<li[^>]*>(.*?)</li>", ref_body, re.S):
                    text = strip_tags(lm.group(1))
                    if len(text) < 15:
                        continue
                    _li = re.sub(r'<a class="auto"[^>]*>.*?</a>', "", lm.group(1),
                                 flags=re.S)
                    url = (re.search(r'href="(https?://[^"]+)"', _li)
                           or re.search(r"https?://[^\s<]+", text))
                    sec_refs.append({
                        "num": len(sec_refs) + 1, "text": text,
                        "url": (url.group(1) if url and url.re.groups
                                else (url.group(0) if url else ""))})
            page["refs"].extend(sec_refs)

    return page


def write(path, text):
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(text, encoding="utf-8")


def toc_json(page, date, sha):
    return json.dumps({
        "project": page["slug"], "title": page["title"],
        "generated_at": date, "git": sha,
        "chapters": [{"id": s["id"], "title": s["title"],
                      "headings": [{"level": lv, "text": tx, "id": slugify(tx)}
                                   for lv, tx in s["headings"]]}
                     for s in page["sections"]],
    }, ensure_ascii=False, indent=1)


def tables_csv(page, date, sha):
    out = 0
    for i, tb in enumerate(page["tables"], 1):
        cap_slug = slugify(tb["caption"])[:70] or f"table-{i}"
        path = ROOT / page["slug"] / "tables" / f"{i:02d}-{cap_slug}.csv"
        path.parent.mkdir(parents=True, exist_ok=True)
        buf = io.StringIO()
        w = csv.writer(buf)
        w.writerow([f"# {tb['caption']} | section: {tb['section']} | "
                    f"generated_at: {date} | git: {sha}"])
        for row in tb["rows"]:
            w.writerow(row)
        write(path, buf.getvalue())
        out += 1
    return out


def bib_escape(s):
    for ch in "\\{}%#_":
        s = s.replace(ch, "\\" + ch if ch in "\\{}%" else ch.replace(ch, "\\" + ch))
    return re.sub(r"\s+", " ", s).strip(" |")


def references_bib(page, date, sha):
    if not page["refs"]:
        return 0
    lines = [f"% {page['slug']} references | generated_at {date} | git {sha}"]
    seen = set()
    for r in page["refs"]:
        key = r["url"] or r["text"][:60]
        if key in seen:
            continue
        seen.add(key)
        title = r["text"].split(" — ")[0].split(" - ")[0][:300]
        note = r["text"][:500]
        entry = [f"@misc{{{page['slug']}_ref{r['num']},",
                 f"  title = {{{bib_escape(title)}}},"]
        if r["url"]:
            entry.append(f"  url = {{{r['url']}}},")
        entry.append(f"  note = {{{bib_escape(note)}}}")
        entry.append("}")
        lines.append("\n".join(entry))
    write(ROOT / page["slug"] / "references.bib", "\n\n".join(lines) + "\n")
    return len(seen)


def claims_jsonl(page, date, sha):
    if not page["claims"]:
        return 0
    lines = []
    for i, c in enumerate(page["claims"], 1):
        rec = {"id": f"{page['slug']}#c{i:03d}", "project": page["slug"],
               "chapter": c["section"], "heading": c["heading"],
               "claim_class": c["class"], "text": c["text"],
               "generated_at": date, "git": sha}
        lines.append(json.dumps(rec, ensure_ascii=False))
    write(ROOT / page["slug"] / "claims.jsonl", "\n".join(lines) + "\n")
    return len(lines)


def project_llms(page, oneline):
    L = [f"# {page['slug']} — {page['title']}", "",
         f"> {oneline}", "",
         "Canonical chapter prose: `sources/*.md`. Structured exports: "
         "`toc.json`, `tables/*.csv`, `claims.jsonl`, `references.bib`.", "",
         "## Chapters", ""]
    for s in page["sections"]:
        L.append(f"- [{s['title']}](index.html#{s['id']})")
    L.append("")
    write(ROOT / page["slug"] / "llms.txt", "\n".join(L))


def snippet(html, n=180):
    m = re.search(r"<p[^>]*>(.*?)</p>", html, re.S)
    if not m:
        return ""
    t = strip_tags(m.group(1))
    return t[:n] + ("…" if len(t) > n else "")


def main():
    date, sha = provenance()
    pages = {}
    for p in PROJECTS:
        pages[p.slug] = parse_page(p.slug)

    # per-project exports
    counts = {"tables": 0, "refs": 0, "claims": 0}
    for slug, page in pages.items():
        write(ROOT / slug / "toc.json", toc_json(page, date, sha))
        counts["tables"] += tables_csv(page, date, sha)
        counts["refs"] += references_bib(page, date, sha)
        counts["claims"] += claims_jsonl(page, date, sha)
        project_llms(page, ONELINE.get(slug, page["title"]))

    # root search index
    search = []
    for p in PROJECTS:
        html = (ROOT / p.slug / "index.html").read_text(encoding="utf-8")
        for s in pages[p.slug]["sections"]:
            search.append({"project": p.slug, "id": s["id"], "title": s["title"],
                           "snippet": s.get("snippet", "")})
    write(ROOT / "search-index.json", json.dumps(
        {"generated_at": date, "git": sha, "items": search},
        ensure_ascii=False, indent=1))

    # root llms.txt
    L = ["# researchagent", "",
         "> Agents researching agents, from agent to LLM to software to hardware "
         "to silicon — a static, evidence-disciplined multi-project research report.",
         "",
         "Every claim carries an evidence class (`reported` / `estimate` / "
         "`unverified`, or an explicit `[not-checked]` gap marker) and every "
         "citation carries a date. Chapter prose is canonical Markdown under "
         "`<project>/sources/*.md`; the HTML pages are generated from it.",
         "",
         "## Projects", ""]
    for p in PROJECTS:
        L.append(f"- [{p.slug}]({PUBLISHED_ROOT}/{p.slug}/) — {ONELINE.get(p.slug, '')}")
    L += ["", "## Machine-readable exports (regenerated with the pages)", "",
          "- `<project>/llms.txt` — chapter map with anchors",
          "- `<project>/toc.json` — heading tree + stable anchors",
          "- `<project>/tables/*.csv` — every rendered table as a dataset",
          "- `<project>/claims.jsonl` — evidence-tagged claims with chapter anchors",
          "- `<project>/references.bib` — numbered reference sections as BibTeX",
          "- `search-index.json` — cross-project chapter index",
          "- `kb/graph.json` — chapters/tables/claims/sources and their relations",
          "- every page carries JSON-LD (schema.org WebPage) in `<head>`",
          "",
          "## Conventions", "",
          "- Evidence classes: `reported` (published/primary), `estimate` "
          "(derived/illustrative), `unverified`/`not-checked` (known gap).",
          "- Numbered sidebars are `N. Title`; captions derive from the chapter "
          "number (see REPORTING.md directives).",
          "- Dated copies (`<project>-<model>-<date>.html`) are per-day snapshots.",
          ""]
    write(ROOT / "llms.txt", "\n".join(L))

    # knowledge graph
    anchor_owner = {}
    for slug in pages:
        html = (ROOT / slug / "index.html").read_text(encoding="utf-8")
        secs = [(m.start(), m.group(1)) for m in
                re.finditer(r'<section[^>]*\sid="([^"]+)"', html)]
        own = {}
        for m in re.finditer(r'id="([^"]+)"', html):
            sid = None
            for sp, s in secs:
                if sp < m.start():
                    sid = s
                else:
                    break
            own[m.group(1)] = sid
        anchor_owner[slug] = own
    nodes, edges, broken = [], [], []
    for p in PROJECTS:
        nodes.append({"id": f"proj:{p.slug}", "type": "project", "label": p.slug,
                      "url": p.published_url})
    src_seen = {}
    for slug, page in pages.items():
        for i, s in enumerate(page["sections"], 1):
            cid = f"{slug}#{s['id']}"
            nodes.append({"id": cid, "type": "chapter", "label": s["title"],
                          "project": slug,
                          "url": f"{PUBLISHED_ROOT}/{slug}/index.html#{s['id']}"})
            edges.append({"from": cid, "to": f"proj:{slug}", "type": "partOf"})
            for l in page["links"]:
                if l.get("from_section") != s["id"]:
                    continue
                tid = f"{l['to']}#{l['anchor']}"
                if any(n["id"] == tid for n in nodes):
                    edges.append({"from": cid, "to": tid, "type": "linksTo"})
                elif l["to"] in pages and l["to"] in anchor_owner:
                    owner = anchor_owner[l["to"]].get(l["anchor"])
                    if owner:
                        edges.append({"from": cid, "to": f"{l['to']}#{owner}",
                                      "type": "linksTo", "via": "anchor"})
                    else:
                        broken.append(f"{cid} -> {tid}")
                else:
                    broken.append(f"{cid} -> {tid}")
        for t in page["tables"]:
            tid = f"{slug}#tbl:{hashlib.sha1((t['caption']+t['section']).encode()).hexdigest()[:8]}"
            nodes.append({"id": tid, "type": "table", "label": t["caption"],
                          "project": slug})
            edges.append({"from": tid, "to": f"{slug}#{t['section']}", "type": "inChapter"})
        for c in page["claims"]:
            cid = f"{slug}#clm:{hashlib.sha1((c['text'][:80]+c['section']).encode()).hexdigest()[:8]}"
            nodes.append({"id": cid, "type": "claim", "label": c["text"][:140],
                          "claim_class": c["class"], "project": slug})
            edges.append({"from": cid, "to": f"{slug}#{c['section']}", "type": "inChapter"})
        for r in page["refs"]:
            if not r["url"]:
                continue
            key = r["url"].split("#")[0]
            if key not in src_seen:
                sid = "src:" + hashlib.sha1(key.encode()).hexdigest()[:10]
                src_seen[key] = sid
                nodes.append({"id": sid, "type": "source", "label": key[:120],
                              "url": key})
            # cite from every chapter of the page (refs sections are chapter-level)
            for s in page["sections"]:
                if re.search(r"references|appendix c", s["title"], re.I):
                    edges.append({"from": f"{slug}#{s['id']}",
                                  "to": src_seen[key], "type": "cites"})
    write(ROOT / "kb" / "graph.json", json.dumps(
        {"generated_at": date, "git": sha,
         "stats": {"broken_links": sorted(set(broken)),
                   "projects": len(PROJECTS),
                   "chapters": sum(len(p["sections"]) for p in pages.values()),
                   "tables": sum(len(p["tables"]) for p in pages.values()),
                   "claims": sum(len(p["claims"]) for p in pages.values()),
                   "sources": len(src_seen)},
         "nodes": nodes,
         "edges": [dict(x) for x in {tuple(sorted(e.items())) for e in edges}]},
        ensure_ascii=False, indent=1))

    print(f"broken cross-page links: {len(set(broken))}"
          + ("" if not broken else " -> " + ", ".join(sorted(set(broken))[:8])))
    print(f"KB exports written: {counts['tables']} table CSVs, "
          f"{counts['refs']} reference entries, {counts['claims']} claims, "
          f"{len(nodes)} graph nodes, {len(edges)} edges, "
          f"{len(search)} search items | generated_at={date} git={sha}")


if __name__ == "__main__":
    main()
