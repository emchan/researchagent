#!/usr/bin/env python3
"""Generate the researchagent repository index."""

from __future__ import annotations

import html
import json
import os
import re
from dataclasses import dataclass
from datetime import date
from pathlib import Path

ROOT = Path(__file__).resolve().parent
PUBLISHED_ROOT = "https://emchan.github.io/researchagent"


@dataclass(frozen=True)
class Project:
    slug: str
    name: str
    published_url: str
    local_url: str
    source_url: str
    doc_links: tuple = ()


PROJECTS = [
    Project(
        slug="academy",
        name="academy",
        published_url=f"{PUBLISHED_ROOT}/academy/",
        local_url="academy/index.html",
        source_url="academy/index.html",
    ),
    Project(
        slug="applications",
        name="applications",
        published_url=f"{PUBLISHED_ROOT}/applications/",
        local_url="applications/index.html",
        source_url="applications/index.html",
    ),
    Project(
        slug="disruptive",
        name="disruptive",
        published_url=f"{PUBLISHED_ROOT}/disruptive/",
        local_url="disruptive/index.html",
        source_url="disruptive/index.html",
    ),
    Project(
        slug="evolution",
        name="evolution",
        published_url=f"{PUBLISHED_ROOT}/evolution/",
        local_url="evolution/index.html",
        source_url="evolution/index.html",
    ),
    Project(
        slug="llm",
        name="llm",
        published_url=f"{PUBLISHED_ROOT}/llm/",
        local_url="llm/index.html",
        source_url="llm/index.html",
    ),
    Project(
        slug="aihw",
        name="aihw",
        published_url=f"{PUBLISHED_ROOT}/aihw/",
        local_url="aihw/index.html",
        source_url="aihw/index.html",
    ),
    Project(
        slug="hwaccel",
        name="hwaccel",
        published_url=f"{PUBLISHED_ROOT}/hwaccel/",
        local_url="hwaccel/index.html",
        source_url="hwaccel/index.html",
    ),
    Project(
        slug="tensorverify",
        name="tensorverify",
        published_url=f"{PUBLISHED_ROOT}/tensorverify/",
        local_url="tensorverify/index.html",
        source_url="tensorverify/index.html",
    ),
    Project(
        slug="isagent",
        name="isagent",
        published_url=f"{PUBLISHED_ROOT}/isagent/",
        local_url="isagent/index.html",
        source_url="isagent/index.html",
    ),
    Project(
        slug="agentic-ecosystem",
        name="agentic-ecosystem",
        published_url=f"{PUBLISHED_ROOT}/agentic-ecosystem/",
        local_url="agentic-ecosystem/index.html",
        source_url="agentic-ecosystem/index.html",
    ),
    Project(
        slug="agentomics",
        name="agentomics",
        published_url=f"{PUBLISHED_ROOT}/agentomics/",
        local_url="agentomics/index.html",
        source_url="agentomics/index.html",
    ),
    Project(
        slug="appendix",
        name="appendix",
        published_url=f"{PUBLISHED_ROOT}/appendix/",
        local_url="appendix/index.html",
        source_url="appendix/index.html",
    ),
]

# Research-flow order, matching README.md. Keep this list explicit so new projects are
# deliberately added rather than accidentally published.
PROJECT_SLUGS = [project.slug for project in PROJECTS]


# One-line descriptions for the executive summary (keep in sync with the Focus column of the
# root README Projects table; the generator emits them, never hand-edit index.html).
ONELINE = {
    "academy": "The foundation, read first — Feynman-style basics (CPUs, GPUs, numbers, AI/ML, LLMs, kernels/systems, quantum) plus the Kernel Academy track; every subproject builds on it. Kept to essentials only: deep-dive and hood-open material (pipeline circuits, Vortex internals, dual/multi-sourcing, compilers, networking topologies) lives in the appendix section.",
    "applications": "Concrete applications and benchmarks — from financial risk and customer support to coding agents, Terminal-Bench, and verification scoring.",
    "disruptive": "Horizon scanning for upcoming trends across labs, papers, and vendors — scored by impact, disruption, and confidence.",
    "evolution": "The grounding layer: for each disruptive path, what must be true at every stack level (compute, memory, interconnect, applications, ecosystem) and where co-optimization can occur.",
    "llm": "Popular LLM architectures and trends: mechanisms, evolution, timelines, benchmarks, and research directions.",
    "aihw": "AI hardware itself — systolic arrays, tensor cores, memory, interconnects, packaging, and vendor manuals.",
    "hwaccel": "Real-world hardware acceleration — kernel catalogs, per-project findings, backend gaps, and repository evidence.",
    "tensorverify": "Formal verification of tensor kernels (PTX/SASS and other ISAs): semantics, fusion, GEMM, coherence, and cross-hardware applicability.",
    "isagent": "ISA deep-dive atlas — master component table and per-instruction cheat sheets for CPU, GPU, and ASIC ISAs, by version, with cross-ISA equivalents.",
    "agentic-ecosystem": "Agentic-AI infrastructure and strategy — workloads, KV/memory, networking, racks, power, cost, and vendor scenarios.",
    "agentomics": "The economics of intelligence — tokenomics (per-token price by provider and use case), Agentomics (per-agent, per-sandbox, spot-fleet cost), and the cost of solving problems (per-solved-task cost on SWE-bench/τ-bench/Terminal-Bench; recompute vs cache), plus the TCO levers that move the price; interactive infographics: accelerator speed-vs-capacity and CPU density-vs-speed.",
}


def slugify(value: str) -> str:
    value = re.sub(r"[*`_\[\]()]", "", value).strip().lower()
    value = re.sub(r"[^a-z0-9]+", "-", value).strip("-")
    return value or "section"


def heading(level: int, heading_id: str, title: str) -> str:
    escaped_title = html.escape(title)
    escaped_id = html.escape(heading_id, quote=True)
    return (
        f'<h{level} id="{escaped_id}" tabindex="-1">'
        f'<a class="hash-link" href="#{escaped_id}" '
        f'aria-label="Jump to {escaped_title}">#</a> '
        f"{escaped_title}</h{level}>"
    )


def md_inline(text: str) -> str:
    """Escape-first markdown inline conversion for README cell text
    (scope/boundaries/outline): links, code spans, bold — so raw ** / [..](..)
    syntax from the README table never leaks visibly into the root index."""
    s = html.escape(text, quote=False)
    s = re.sub(r"\[([^\]]+)\]\(([^)]+)\)", r'<a href="\2">\1</a>', s)
    s = re.sub(r"`([^`]+)`", r"<code>\1</code>", s)
    s = re.sub(r"\*\*([^*]+)\*\*", r"<strong>\1</strong>", s)
    return s


def root_scope(project_slug: str) -> str:
    readme = (ROOT / "README.md").read_text(encoding="utf-8")
    marker = f"| **[{project_slug}]("
    for line in readme.splitlines():
        if not line.startswith(marker):
            continue
        cells = [cell.strip() for cell in line.strip().strip("|").split("|")]
        if len(cells) >= 2:
            return cells[1]
    raise ValueError(f"Could not find scope for {project_slug} in README.md")


def root_boundaries(project_slug: str) -> str:
    readme = (ROOT / "README.md").read_text(encoding="utf-8")
    marker = f"| **[{project_slug}]("
    for line in readme.splitlines():
        if not line.startswith(marker):
            continue
        cells = [cell.strip() for cell in line.strip().strip("|").split("|")]
        if len(cells) >= 3:
            return cells[2]
    return ""


def procedure_outline(text: str) -> list[str]:
    heading_match = re.search(r"(?m)^##\s+(?:Procedure|Recipe)\s*$", text)
    if not heading_match:
        return []

    start = heading_match.end()
    next_section = re.search(r"(?m)^##\s+", text[start:])
    end = start + next_section.start() if next_section else len(text)
    procedure = text[start:end]

    items: list[str] = []
    for match in re.finditer(r"(?m)^\d+\.\s+\*\*(.+?)\*\*", procedure, re.S):
        item = re.sub(r"\s+", " ", match.group(1)).strip()
        items.append(item)
    return items


def llm_outline(text: str) -> list[str]:
    items: list[str] = []
    for line in text.splitlines():
        match = re.match(r"^###\s+(.+?)\s*$", line)
        if match and match.group(1).startswith("Chapter "):
            items.append(match.group(1))
    for line in text.splitlines():
        if line.startswith("### References"):
            items.append("References")
            break
    return items


def agentic_outline(text: str) -> list[str]:
    items: list[str] = []
    for line in text.splitlines():
        stripped = line.strip()
        part = re.match(r"^###\s+(Part\s+[IVX]+:\s+.+?)\s*$", stripped)
        chapter = re.match(r"^####\s+(Ch\s+\d+\.\s+.+?)\s*$", stripped)
        appendix = re.match(r"^-\s+\*\*(Appendix\s+[A-Z]:\s+.+?)\*\*", stripped)
        if part:
            items.append(part.group(1))
        elif chapter:
            items.append(chapter.group(1))
        elif appendix:
            items.append(appendix.group(1))
    return items


def academy_outline(text: str) -> list[str]:
    """Academy curriculum table rows: | # | Chapter | ... |."""
    items: list[str] = []
    for line in text.splitlines():
        m = re.match(r"^\|\s*(\d+)\s*\|\s*([^|]+?)\s*\|", line)
        if not m:
            continue
        num, chapter = m.group(1), m.group(2).strip()
        items.append(f"Ch. {num}: {chapter}")
    return items


def project_outline(project_slug: str, text: str) -> list[str]:
    if project_slug == "llm":
        items = llm_outline(text)
    elif project_slug == "agentic-ecosystem":
        items = agentic_outline(text)
    elif project_slug == "academy":
        items = academy_outline(text)
    else:
        items = procedure_outline(text)

    # Preserve order while removing duplicates.
    seen: set[str] = set()
    unique: list[str] = []
    for item in items:
        normalized = re.sub(r"\s+", " ", item).strip()
        if normalized and normalized not in seen:
            seen.add(normalized)
            unique.append(normalized)
    return unique


def render_link(label: str, target: str, class_name: str = "") -> str:
    class_attr = f' class="{class_name}"' if class_name else ""
    return f'<a{class_attr} href="{html.escape(target, quote=True)}">{html.escape(label)}</a>'


def _norm_words(text: str) -> list[str]:
    return re.findall(r"[a-z0-9]+", text.lower())


_LEAD_NOISE = {"ch", "chapter", "step", "section", "number", "no"}


def _trim_lead(words: list[str]) -> list[str]:
    out = list(words)
    while out and (out[0].isdigit() or out[0] in _LEAD_NOISE):
        out.pop(0)
    return out


def heading_id_map(slug: str) -> list:
    """[(leading-word tuple, id)] for headings in {slug}/index.html, in document order."""
    path = ROOT / slug / "index.html"
    if not path.exists():
        return []
    s = path.read_text(encoding="utf-8")
    out = []
    for hid, inner in re.findall(r'<h[1-4] id="([^"]+)"[^>]*>(.*?)</h[1-4]>', s, re.S):
        words = tuple(_trim_lead(_norm_words(re.sub(r"<[^>]+>", "", inner))))
        if words:
            out.append((words, hid))
    return out


def outline_target(slug: str, item: str, idmap: list) -> str:
    """Relative href for an outline entry: subproject main anchor when the entry
    text leads the same words as a heading there, else the subproject main top."""
    words = _trim_lead(_norm_words(item))
    if words:
        for hw, hid in idmap:
            n = min(len(words), len(hw))
            if n >= 2 and hw[:n] == tuple(words[:n]):
                return f"{slug}/index.html#{hid}"
    return f"{slug}/index.html"


def render_project(project: Project, scope: str, boundaries: str, outline: list[str]) -> str:
    project_id = project.slug
    scope_id = f"{project_id}-scope"
    outline_id = f"{project_id}-outline"

    source_readme = project.source_url
    published_link = render_link("Published project", project.published_url, "project-link")
    readme_link = render_link("Project page", source_readme, "project-link")
    # Link to the project's source on GitHub (tree URL) rather than a checked-in output copy,
    # so the link stays correct on forks/mirrors and always lands on the current README tree.
    github_link = render_link(
        "GitHub project",
        f"https://github.com/emchan/researchagent/tree/main/{project.slug}",
        "project-link",
    )

    idmap = heading_id_map(project.slug)
    outline_items = []
    for index, item in enumerate(outline, start=1):
        item_id = f"{project_id}-outline-{index}"
        target = outline_target(project.slug, item, idmap)
        outline_items.append(
            f'<li id="{html.escape(item_id, quote=True)}" tabindex="-1">'
            f'<a href="{target}">{md_inline(item)}</a></li>'
        )

    if not outline_items:
        outline_items.append(
            f'<li id="{project_id}-outline-1" tabindex="-1">'
            "No numbered procedure headings found; see project README.</li>"
        )

    links = "\n        ".join(
        link
        for link in [
            published_link,
            readme_link,
            github_link,
            *(render_link(label, target, "project-link") for label, target in project.doc_links),
        ]
        if link
    )
    boundaries_html = ""
    if boundaries:
        boundaries_html = f"\n      <p><strong>Boundaries:</strong> {md_inline(boundaries)}</p>"

    return f"""
    <section class="project" id="{html.escape(project_id, quote=True)}" data-project="{html.escape(project_id, quote=True)}" aria-labelledby="{html.escape(project_id, quote=True)}-heading" tabindex="-1">
      {heading(2, project_id + "-heading", project.name)}
      <div class="project-links">
        {links}
      </div>
      {heading(3, scope_id, "Scope")}
      <p>{md_inline(scope)}</p>{boundaries_html}
      {heading(3, outline_id, "Outline")}
      <ol class="outline">
        {"".join(outline_items)}
      </ol>
    </section>
    """


def ledger_section() -> str:
    """Render the token-usage/cost block on the root index from
    token_ledger.json (written by update_token_ledger.py)."""
    import json
    path = ROOT / "token_ledger.json"
    if not path.exists():
        return ""
    try:
        led = json.loads(path.read_text(encoding="utf-8"))
    except Exception:
        return ""
    t = led.get("totals", {})
    cost = led.get("cost", {})
    api = cost.get("hypothetical_api_prices_usd", {})
    api_items = "".join(f"<li>{html.escape(k)}: ${v:,.0f}</li>" for k, v in api.items())

    def fmt(n):
        return f"{n:,.0f}"

    rows = [
        ("Input (context sent to the model)", fmt(t.get("input", 0))),
        ("Output / writing", fmt(t.get("output_writing", 0))),
        ("Thinking / reasoning", fmt(t.get("thinking", 0))),
        ("Error-correction work (proxy: failed/interrupted sessions)",
         f"{fmt(t.get('error_correction_proxy_input', 0))} in / "
         f"{fmt(t.get('error_correction_proxy_output', 0))} out / "
         f"{fmt(t.get('error_correction_proxy_thinking', 0))} think"),
        ("Cache reads (prompt cache)", fmt(t.get("cache_read", 0))),
    ]
    body_rows = "".join(f"<tr><td>{html.escape(a)}</td><td>{b}</td></tr>" for a, b in rows)
    return (
        '<section class="exec-summary" id="token-ledger" aria-labelledby="token-ledger-heading">'
        + heading(2, "token-ledger-heading", "Token usage & cost (estimates)")
        + "<p class=\"muted\">Kept current by <code>update_token_ledger.py</code>; "
          "full ledger in <a href=\"token_ledger.json\">token_ledger.json</a> "
          "and the README. Most work ran on local Qwen4 via LM Studio, so the real "
          "cost was electricity only. Hypothetical API rows use dated list-price "
          "fetches (source + fetch date in each label; see "
          "<code>token_ledger.json</code> sources.api_price_points).</p>"
        + f'<div class="tablewrap" tabindex="0"><table><thead><tr><th>Category</th><th>Tokens</th></tr></thead><tbody>{body_rows}</tbody></table></div>'
        + f"<p><strong>Actual cost:</strong> {html.escape(cost.get('actual', 'n/a'))}</p>"
        + f"<p><strong>Hypothetical API-list-price cost of the same volume:</strong></p><ul>{api_items}</ul>"
        + "</section>"
    )


def interactive_map_html() -> str:
    """Radial hub map for the root index: academy centered, the other subprojects
    arranged around it in research-flow order (PROJECTS[1:]). Each node is a link to
    the published project page; hovering/focusing a node highlights it and its edges
    and shows its scope in the detail panel. Self-contained (inline <style>/<script>,
    no external deps)."""
    import math
    academy = PROJECTS[0]
    ring = PROJECTS[1:]
    n = len(ring)
    cx, cy = 420.0, 345.0
    R = 250.0
    node_r = 27.0
    center_r = 52.0

    def polar(theta: float, r: float):
        return (cx + r * math.cos(theta), cy + r * math.sin(theta))

    spokes: list[str] = []
    ringlines: list[str] = []
    nodes: list[str] = []
    for i, p in enumerate(ring):
        theta = 2 * math.pi * i / n - math.pi / 2
        x, y = polar(theta, R)
        nx, ny = polar(2 * math.pi * ((i + 1) % n) / n - math.pi / 2, R)
        spokes.append(
            f'<line class="map-edge map-spoke" x1="{cx:.1f}" y1="{cy:.1f}" x2="{x:.1f}" '
            f'y2="{y:.1f}" data-from="academy" data-to="{p.slug}" />')
        ringlines.append(
            f'<line class="map-edge map-ringline" x1="{x:.1f}" y1="{y:.1f}" x2="{nx:.1f}" '
            f'y2="{ny:.1f}" data-from="{p.slug}" data-to="{ring[(i + 1) % n].slug}" />')
        lx, ly = polar(theta, R + 36)
        cosv = math.cos(theta)
        anchor = "start" if cosv > 0.35 else ("end" if cosv < -0.35 else "middle")
        desc = html.escape(ONELINE.get(p.slug, ""))
        nodes.append(
            f'<a class="map-node" href="{p.published_url}" data-slug="{p.slug}" '
            f'data-name="{html.escape(p.name)}" data-desc="{desc}" tabindex="0" '
            f'aria-label="{html.escape(p.name)} — open this project">'
            f'<circle cx="{x:.1f}" cy="{y:.1f}" r="{node_r:.0f}" />'
            f'<text x="{lx:.1f}" y="{ly + 4:.1f}" text-anchor="{anchor}">{html.escape(p.name)}</text>'
            f'<title>{html.escape(p.name)}: {desc}</title></a>')

    academy_desc = html.escape(ONELINE.get("academy", ""))
    center_node = (
        f'<a class="map-node map-node-center" href="{academy.published_url}" data-slug="academy" '
        f'data-name="academy" data-desc="{academy_desc}" tabindex="0" '
        f'aria-label="academy — the foundation, open this project">'
        f'<circle cx="{cx:.1f}" cy="{cy:.1f}" r="{center_r:.0f}" />'
        f'<text x="{cx:.1f}" y="{cy + 5:.1f}" text-anchor="middle">academy</text>'
        f'<title>academy: {academy_desc}</title></a>')

    css = """
    .map-panel { background: var(--panel); border: 1px solid var(--line); border-radius: 12px;
      padding: 16px; margin: 18px 0 24px; }
    .map-panel svg { display: block; width: 100%; height: auto; max-width: 840px; margin: 0 auto; }
    .map-node { cursor: pointer; outline: none; }
    .map-node circle { fill: var(--bg); stroke: var(--accent); stroke-width: 2;
      transition: fill .12s ease, stroke-width .12s ease; }
    .map-node text { fill: var(--ink); font-size: 13px; font-weight: 600; pointer-events: none; }
    .map-node:hover circle, .map-node:focus circle, .map-node.active circle {
      fill: var(--accent); stroke-width: 3; }
    .map-node:hover text, .map-node:focus text, .map-node.active text { fill: var(--accent); }
    .map-node-center circle { fill: var(--accent); stroke: var(--accent); }
    .map-node-center text { fill: var(--panel); font-size: 16px; font-weight: 700; }
    .map-node-center:hover circle, .map-node-center.active circle { stroke-width: 4; }
    .map-edge { stroke: var(--line); stroke-width: 1.4; }
    .map-spoke { opacity: .4; }
    .map-edge.active { stroke: var(--accent); stroke-width: 2.6; opacity: 1; }
    .map-detail { margin-top: 10px; padding: .6em .8em; border: 1px dashed var(--line);
      border-radius: 8px; color: var(--muted); font-size: .92rem; min-height: 2.4em; }
    .map-detail strong { color: var(--ink); }
    @media (max-width: 720px) { .map-node text { font-size: 11px; } }
    """
    js = """
    (() => {
      const detail = document.getElementById('map-detail');
      if (!detail) return;
      const nodes = Array.from(document.querySelectorAll('.map-node'));
      const edges = Array.from(document.querySelectorAll('.map-edge'));
      const fallback = detail.innerHTML;
      const setActive = (slug) => {
        nodes.forEach((nd) => nd.classList.toggle('active', nd.dataset.slug === slug));
        edges.forEach((ed) => ed.classList.toggle('active',
          ed.dataset.from === slug || ed.dataset.to === slug));
        const nd = nodes.find((x) => x.dataset.slug === slug);
        if (nd) detail.innerHTML = '<strong>' + nd.dataset.name + '</strong> — ' + nd.dataset.desc;
      };
      const clearActive = () => {
        nodes.forEach((nd) => nd.classList.remove('active'));
        edges.forEach((ed) => ed.classList.remove('active'));
        detail.innerHTML = fallback;
      };
      nodes.forEach((nd) => {
        nd.addEventListener('mouseenter', () => setActive(nd.dataset.slug));
        nd.addEventListener('focus', () => setActive(nd.dataset.slug));
        nd.addEventListener('mouseleave', clearActive);
        nd.addEventListener('blur', clearActive);
      });
    })();
    """
    return (
        f"<style>{css}</style>"
        '<section class="map-panel" id="project-map" aria-labelledby="project-map-heading">'
        f'{heading(2, "project-map-heading", "Project map")}'
        '<p class="search-help">academy is the foundation at the center; the other subprojects ring '
        'it in research-flow order. Hover or focus a node to see its scope; click to open it.</p>'
        '<svg viewBox="0 0 840 690" role="group" '
        'aria-label="Radial map of the subprojects with academy at the center">'
        + "".join(spokes) + "".join(ringlines) + "".join(nodes) + center_node +
        '</svg>'
        '<div class="map-detail" id="map-detail" role="status" aria-live="polite">'
        f'<strong>academy</strong> — {academy_desc}</div>'
        '</section>'
        f"<script>{js}</script>"
    )


def render(projects_html: str, exec_html: str, model: str, generated_date: str,
           ledger_html: str = "") -> str:
    search_results_heading = heading(2, "search-results-heading", "Search results")
    page_heading = heading(1, "researchagent", "researchagent")
    shared_link = render_link("Shared report scaffolding", "REPORTING.md")
    readme_link = render_link("Repository README", "https://github.com/emchan/researchagent/blob/main/README.md")
    map_svg = interactive_map_html()

    return f"""<!doctype html>
<html lang="en">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <meta name="description" content="Index of researchagent subprojects, scope, outlines, and shared report scaffolding.">
  <title>researchagent — project index</title>
  <style>
    :root {{
      color-scheme: light dark;
      --bg: #f6f8fc;
      --panel: #ffffff;
      --ink: #17203a;
      --muted: #4a5a7a;
      --accent: #0b63d6;
      --line: #d6deef;
      --warn: #fff4cc;
    }}
    @media (prefers-color-scheme: dark) {{
      :root {{
        --bg: #0f1420;
        --panel: #171e2e;
        --ink: #e8ecf5;
        --muted: #9fb0cc;
        --accent: #5aa9ff;
        --line: #2a3550;
        --warn: #2c2412;
      }}
    }}
    * {{ box-sizing: border-box; }}
    html {{ scroll-behavior: smooth; }}
    body {{
      margin: 0;
      background: var(--bg);
      color: var(--ink);
      font-family: system-ui, -apple-system, "Segoe UI", Roboto, Helvetica, Arial, sans-serif;
      line-height: 1.55;
    }}
    a {{ color: var(--accent); }}
    main {{ max-width: 1100px; margin: 0 auto; padding: 24px 20px 120px; }}
    header {{ max-width: 1100px; margin: 0 auto; padding: 32px 20px 12px; }}
    .skip-link {{
      position: absolute; left: -9999px; top: 8px; background: var(--panel);
      color: var(--ink); padding: .5em; z-index: 1000;
    }}
    .skip-link:focus {{ left: 8px; }}
    h1, h2, h3 {{ line-height: 1.2; }}
    h1 {{ font-size: clamp(1.8rem, 4vw, 2.5rem); margin-bottom: .4rem; }}
    h2 {{ margin-top: 0; }}
    h3 {{ margin-top: 1.4rem; }}
    .hash-link {{
      color: var(--muted); text-decoration: none; font-weight: 700;
      margin-right: .2em; opacity: .72;
    }}
    .hash-link:hover, .hash-link:focus {{ color: var(--accent); opacity: 1; }}
    .meta, .muted {{ color: var(--muted); }}
    .search-panel {{
      background: var(--panel); border: 1px solid var(--line); border-radius: 12px;
      padding: 16px; margin: 18px 0 24px;
    }}
    #project-search {{
      width: 100%; padding: .75em .9em; border: 1px solid var(--line); border-radius: 8px;
      background: var(--bg); color: var(--ink); font: inherit;
    }}
    #project-search:focus {{ outline: 3px solid var(--accent); outline-offset: 2px; }}
    .search-help {{ color: var(--muted); font-size: .92rem; margin-bottom: .5rem; }}
    .search-results {{
      list-style: none; padding: 0; margin: 12px 0 0;
      max-height: 320px; overflow-y: auto;
    }}
    .search-results li {{ margin: 4px 0; }}
    .exec-summary li {{ margin: 6px 0; }}
    .search-results a {{
      display: block; padding: .45em .6em; border-radius: 8px; text-decoration: none;
    }}
    .search-results a:hover, .search-results a:focus {{ background: var(--bg); }}
    .search-result-context {{ color: var(--muted); font-size: .88rem; }}
    .project {{
      background: var(--panel); border: 1px solid var(--line); border-radius: 12px;
      padding: 22px; margin: 24px 0;
    }}
    .project[hidden] {{ display: none; }}
    .project-links {{ display: flex; flex-wrap: wrap; gap: 10px; margin: 12px 0; }}
    .project-links a {{
      border: 1px solid var(--line); border-radius: 8px; padding: .35em .65em;
      text-decoration: none;
    }}
    .tablewrap {{ overflow-x: auto; }}
    .tablewrap table {{ border-collapse: collapse; width: 100%; min-width: 520px; }}
    .tablewrap th, .tablewrap td {{ border: 1px solid var(--line); padding: .45em .6em; text-align: left; }}
    .tablewrap thead th {{ background: var(--panel); }}
    .outline {{ columns: 2; column-gap: 32px; padding-left: 1.4em; }}
    .outline li {{ break-inside: avoid; margin: .35em 0; }}
    .outline li:focus {{ outline: 2px solid var(--accent); outline-offset: 3px; }}
    [hidden] {{ display: none !important; }}
    #ai-notice {{
      position: fixed; right: 12px; bottom: 12px; z-index: 100;
      max-width: min(360px, calc(100vw - 24px)); background: var(--warn); color: var(--ink);
      border: 1px solid var(--line); border-radius: 10px; padding: .65em .8em;
      box-shadow: 0 4px 14px rgba(0,0,0,.25); font-size: .82rem;
    }}
    @media (max-width: 720px) {{
      .outline {{ columns: 1; }}
      #ai-notice {{ left: 12px; right: 12px; max-width: none; }}
    }}
    /* ra-narrow turns <body> into a flex column on narrow screens and pins
       header to order:1; the un-ordered search-panel would otherwise default to
       order:0 and jump above the banner. Keep it after the banner (order:2,
       between header=1 and main=3) to match the desktop DOM order. */
    @media (max-width: 899px) {{
      body > section.search-panel {{ order: 2; }}
    }}
  </style>
</head>
<body>
  <a class="skip-link" href="#main">Skip to content</a>
  <header>
    {page_heading}
    <p><strong>researchagent — using agents to research how agents work, from agent to
       LLM to SW to HW to silicon, and making cross-layer insights along the way.</strong>
       Shared report scaffolding: {shared_link}. Repository instructions: {readme_link}.</p>
    <p class="meta"><strong>Model:</strong> {html.escape(model)} ·
       <strong>Generation date:</strong> {html.escape(generated_date)}</p>
  </header>
    <section class="search-panel" id="project-search-panel" aria-labelledby="project-search-panel-heading">
      {heading(2, "project-search-panel-heading", "Find a project or outline item")}
      <p class="search-help">Live search filters projects and outline entries. Results link to
         sections; use each heading’s <code>#</code> permalink for a stable jump target.</p>
      <label for="project-search">Search projects, scope, boundaries, and outlines</label>
      <input id="project-search" type="search" autocomplete="off" placeholder="e.g. memory, GEMM, verification, racks…"
             aria-controls="search-results" aria-describedby="search-status">
      <p id="search-status" class="muted" aria-live="polite"></p>
      {search_results_heading}
      <ul id="search-results" class="search-results"></ul>
    </section>

  <main id="main">
    {map_svg}
    {exec_html}
    {ledger_html}

    {projects_html}
  </main>

  <div id="ai-notice" role="note">
    <strong>AI-generated — may have mistakes.</strong> Verify important claims against cited
    sources. Model + generation date are shown above; use <code>model not recorded</code> /
    <code>date not recorded</code> when attribution is unavailable.
  </div>

  <script>
    (() => {{
      const search = document.getElementById('project-search');
      const results = document.getElementById('search-results');
      const status = document.getElementById('search-status');
      const projects = Array.from(document.querySelectorAll('section.project'));

      function norm(value) {{
        return (value || '').replace(/\\s+/g, ' ').trim().toLowerCase();
      }}

      function headingTitle(element) {{
        if (!element) return '';
        return norm(element.textContent.replace(/^#\\s*/, ''));
      }}

      function buildIndex() {{
        const items = [];
        document.querySelectorAll('h1[id], h2[id], h3[id]').forEach((element) => {{
          items.push({{
            target: element.id,
            title: headingTitle(element),
            context: 'Section heading',
            text: norm(element.textContent),
            project: element.closest('section.project')?.dataset.project || 'researchagent',
          }});
        }});

        projects.forEach((project) => {{
          const projectName = headingTitle(project.querySelector('h2'));
          items.push({{
            target: project.id,
            title: projectName,
            context: 'Project',
            text: norm(project.textContent),
            project: project.dataset.project,
          }});
          project.querySelectorAll('.outline li[id]').forEach((item) => {{
            items.push({{
              target: item.id,
              title: norm(item.textContent),
              context: `${{projectName}} outline`,
              text: norm(item.textContent + ' ' + projectName),
              project: project.dataset.project,
            }});
          }});
        }});
        return items;
      }}

      function jumpTo(targetId, clearSearch = true) {{
        if (!targetId) return;
        const target = document.getElementById(targetId);
        if (!target) return;
        if (clearSearch && search.value) {{
          search.value = '';
          updateSearch();
        }}
        const project = target.closest('section.project');
        if (project) project.hidden = false;
        const panel = target.closest('[hidden]');
        if (panel) panel.hidden = false;
        history.pushState(null, '', `#${{targetId}}`);
        target.scrollIntoView({{ block: 'start', behavior: 'smooth' }});
        target.focus({{ preventScroll: true }});
      }}

      function resultLink(item) {{
        const li = document.createElement('li');
        const a = document.createElement('a');
        a.href = `#${{item.target}}`;
        const title = document.createElement('span');
        title.textContent = item.title || item.target;
        const context = document.createElement('span');
        context.className = 'search-result-context';
        context.textContent = ` — ${{item.context}}`;
        a.append(title, context);
        a.addEventListener('click', (event) => {{
          event.preventDefault();
          jumpTo(item.target);
        }});
        li.append(a);
        return li;
      }}

      function updateSearch() {{
        const query = norm(search.value);
        const tokens = query.split(' ').filter(Boolean);
        let index = buildIndex();

        projects.forEach((project) => {{
          const projectText = norm(project.textContent);
          project.hidden = tokens.length > 0 && !tokens.every((token) => projectText.includes(token));
        }});

        if (tokens.length) {{
          index = index.filter((item) => {{
            const haystack = norm(`${{item.title}} ${{item.text}} ${{item.context}} ${{item.project}}`);
            return tokens.every((token) => haystack.includes(token));
          }});
        }}

        // Keep results compact: headings and project entries first, outline matches second.
        index.sort((a, b) => {{
          const rank = (item) => item.context === 'Project' ? 0 : item.context === 'Section heading' ? 1 : 2;
          return rank(a) - rank(b);
        }});
        const shown = query ? index.slice(0, 50) : [];
        results.replaceChildren(...shown.map(resultLink));
        status.textContent = query
          ? `${{index.length}} match${{index.length === 1 ? '' : 'es'}}; showing ${{shown.length}}.`
          : `${{projects.length}} subprojects. Type to search live.`;
      }}

      document.querySelectorAll('.hash-link').forEach((link) => {{
        link.addEventListener('click', (event) => {{
          event.preventDefault();
          const targetId = link.getAttribute('href').slice(1);
          jumpTo(targetId, false);
        }});
      }});

      search.addEventListener('input', updateSearch);
      search.addEventListener('keydown', (event) => {{
        if (event.key === 'Enter') {{
          const first = results.querySelector('a');
          if (first) {{
            event.preventDefault();
            first.click();
          }}
        }} else if (event.key === 'Escape') {{
          search.value = '';
          updateSearch();
        }}
      }});

      window.addEventListener('hashchange', () => {{
        if (location.hash.length > 1) jumpTo(decodeURIComponent(location.hash.slice(1)), false);
      }});

      updateSearch();
      if (location.hash.length > 1) {{
        const targetId = decodeURIComponent(location.hash.slice(1));
        requestAnimationFrame(() => jumpTo(targetId, false));
      }}
    }})();
  </script>
</body>
</html>
"""


def main() -> None:
    import sys
    sys.path.insert(0, str(ROOT))
    import reader_controls as rc

    rendered_projects: list[str] = []
    for project in PROJECTS:
        readme_path = ROOT / project.slug / "README.md"
        text = readme_path.read_text(encoding="utf-8")
        scope = root_scope(project.slug)
        boundaries = root_boundaries(project.slug)
        outline = project_outline(project.slug, text)
        rendered_projects.append(render_project(project, scope, boundaries, outline))

    exec_items = "".join(
        f'<li><strong><a href="{project.slug}/">'
        f"{html.escape(project.name)}</a></strong> — {html.escape(ONELINE.get(project.slug, root_scope(project.slug)))}</li>"
        for project in PROJECTS
    )
    exec_html = (
        f'<section class="exec-summary" aria-labelledby="executive-summary-heading">'
        f'{heading(2, "executive-summary-heading", "Executive summary")}'
        f"<p>{len(PROJECTS)} linked subprojects, each a controlled test of autonomous deep research "
        "on a different layer of the stack. Start here, then dive into any project:</p>"
        f"<ul>{exec_items}</ul>"
        '<div class="takeaways"><strong>Takeaways — Executive summary</strong><ul>'
        "<li>Each subproject owns one layer of the stack; start from the Academy basics, then follow cross-links.</li>"
        "<li>Canonical homes decide conflicts: hardware mechanisms, ISA facts, kernel evidence, and proofs each live in exactly one project.</li>"
        "<li>Every claim carries evidence tags and access dates; reported is not the same as reproduced.</li>"
        "</ul></div></section>"
    )

    generated_date = os.environ.get("REPORT_DATE") or date.today().isoformat()
    model = (os.environ.get("REPORT_MODEL") or os.environ.get("MODELNAME")
             or "Qwen4 35B A3B (lmstudio-nimo/qwen/qwen4-35b-a3b)")
    output = render("\n".join(rendered_projects), exec_html, model, generated_date,
                    ledger_html=ledger_section())
    # Reader theme switcher (Light/Dark/Auto, shared ra-theme key). Layout toggle
    # omitted: the root index is a single scrolling page with no tab/sidebar
    # structure to switch (disposition recorded in PROGRESS.md). Light values are
    # this page's committed palette verbatim; dark values are the page's existing
    # prefers-color-scheme dark set (repo reference dark palette).
    light_root = {
        "--bg": "#f6f8fc", "--panel": "#ffffff", "--ink": "#17203a",
        "--muted": "#4a5a7a", "--accent": "#0b63d6", "--line": "#d6deef",
        "--warn": "#fff4cc",
    }
    dark_root = {
        "--bg": "#0f1420", "--panel": "#171e2e", "--ink": "#e8ecf5",
        "--muted": "#9fb0cc", "--accent": "#5aa9ff", "--line": "#2a3550",
        "--warn": "#2c2412",
    }
    output = rc.inject(output, "root", light_root, dark_root,
                       default_layout=None, controls_anchor="<header")
    output = "\n".join(line.rstrip() for line in output.splitlines()) + "\n"
    (ROOT / "index.html").write_text(output, encoding="utf-8")


if __name__ == "__main__":
    main()
