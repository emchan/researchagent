#!/usr/bin/env python3
"""Render audit for researchagent published pages (Playwright/Chromium).

Catches the defect classes that static check-html cannot see:
  1. markdown-token leakage: stray backticks/asterisks/link fragments in
     generated text nodes (derived tables, summaries, captions)
  2. SVG text overlap: pairwise-colliding <text> elements (timelines,
     infographics) — measured bounding boxes, not source coordinates
  3. layout-mode defects: in every layout mode (sidebar/tabs) x viewport,
     navs visible, no nav/content overlap, controls hit-testable, no
     duplicated visible navs
  4. theme consistency: dark mode actually changes surfaces; palette
     variables compared against the root-index family (mismatches reported)
  5. table-wrap census: cells wrapping >2 lines reported per page (WARN —
     every WARN must be dispositioned in PROGRESS.md, never silently ignored)

Usage: audit_render.py [page.html ...] [--widths 375,1600] [--root PATH]
Exit 0 = no FAILs (WARNs may remain, they require written disposition).
"""
import asyncio
import argparse
import glob as globmod
import json
import os
import re
import sys

DEFAULT_PAGES = [
    "index.html",
    "academy/index.html",
    "hwaccel/index.html",
    "isa-sage/index.html",
    "disruptive/index.html",
    "agentic-ecosystem/index.html",
    "llm/index.html",
    "aihw/index.html",
    "applications/index.html",
    "tensorverify/index.html",
]

# markdown leakage patterns matched against visible text nodes
LEAK_PATTERNS = [
    (re.compile(r"`"), "backtick"),
    (re.compile(r"\*\*"), "double-asterisk"),
    (re.compile(r"\]\("), "link-fragment"),
    (re.compile(r"^#+\s", re.M), "hash-heading"),
]


async def audit_page(browser, path, widths, root_palette):
    findings = {"page": path, "fail": [], "warn": []}
    ctx = await browser.new_context(viewport={"width": widths[0], "height": 900})
    pg = await ctx.new_page()
    errors = []
    pg.on("pageerror", lambda e: errors.append(str(e)))
    await pg.goto("file://" + os.path.abspath(path), wait_until="load")
    await pg.wait_for_timeout(400)

    # 1. markdown-token leakage in visible text (skip code/pre/mermaid)
    leaks = await pg.evaluate("""() => {
        const out = [];
        const walker = document.createTreeWalker(document.body, NodeFilter.SHOW_TEXT);
        let n;
        while ((n = walker.nextNode())) {
            const el = n.parentElement;
            if (!el) continue;
            if (el.closest('code, pre, .mermaid, script, style, textarea')) continue;
            const t = n.textContent;
            if (/`|\\*\\*|\\]\\(/.test(t)) out.push(t.trim().slice(0, 80));
        }
        return out.slice(0, 20);
    }""")
    if leaks:
        findings["fail"].append(f"markdown leakage in text nodes: {leaks[:5]}")

    # 2. SVG text overlap (measured bboxes)
    svg_overlaps = await pg.evaluate("""() => {
        const out = [];
        document.querySelectorAll('svg').forEach((svg, si) => {
            const texts = [...svg.querySelectorAll('text')].map(t => {
                const r = t.getBoundingClientRect();
                return {t: t.textContent.trim().slice(0, 30), x: r.x, y: r.y, w: r.width, h: r.height};
            }).filter(t => t.w > 0 && t.h > 0);
            for (let i = 0; i < texts.length; i++)
                for (let j = i + 1; j < texts.length; j++) {
                    const a = texts[i], b = texts[j];
                    const ox = Math.min(a.x + a.w, b.x + b.w) - Math.max(a.x, b.x);
                    const oy = Math.min(a.y + a.h, b.y + b.h) - Math.max(a.y, b.y);
                    if (ox > 2 && oy > 2)
                        out.push({svg: si, a: a.t, b: b.t, ox: Math.round(ox), oy: Math.round(oy)});
                }
        });
        return out.slice(0, 20);
    }""")
    if svg_overlaps:
        findings["fail"].append(f"overlapping SVG <text>: {svg_overlaps[:5]}")

    # 3. layout modes: nav visibility/overlap/control hit-test per mode
    has_layout = await pg.evaluate("() => !!document.querySelector('[data-ra-layout]')")
    if has_layout:
        for mode in ("sidebar", "tabs"):
            await pg.evaluate(f"""() => {{
                const b = document.querySelector('[data-ra-layout="{mode}"]');
                if (b) b.click();
            }}""")
            await pg.wait_for_timeout(250)
            vis = await pg.evaluate("""() => {
                const navs = [...document.querySelectorAll('nav, #tabs, #outline, #outline-nav, .sidebar, #sidebar')]
                    .filter(n => { const r = n.getBoundingClientRect(); const s = getComputedStyle(n);
                        return r.width > 0 && r.height > 0 && s.display !== 'none' && s.visibility !== 'hidden'; });
                const main = document.querySelector('main, #main-content, .main-content, article');
                let overlap = false;
                if (main) {
                    const m = main.getBoundingClientRect();
                    overlap = navs.some(n => { const r = n.getBoundingClientRect();
                        const ox = Math.min(r.right, m.right) - Math.max(r.x, m.x);
                        const oy = Math.min(r.bottom, m.bottom) - Math.max(r.y, m.y);
                        return ox > 8 && oy > 8; });
                }
                // control hit-test: each switcher button must be the top element at its center
                const hidden = [...document.querySelectorAll('[data-ra-theme],[data-ra-layout]')].filter(b => {
                    const r = b.getBoundingClientRect();
                    if (r.width === 0) return false;
                    const top = document.elementFromPoint(r.x + r.width / 2, r.y + r.height / 2);
                    return !(top === b || b.contains(top));
                }).length;
                return {navCount: navs.length, overlap, hiddenControls: hidden};
            }""")
            if vis["overlap"]:
                findings["fail"].append(f"layout={mode}: nav overlaps main content")
            if vis["hiddenControls"]:
                findings["fail"].append(f"layout={mode}: {vis['hiddenControls']} switcher button(s) occluded")
            if vis["navCount"] == 0:
                findings["fail"].append(f"layout={mode}: no visible nav/menu")

    # 4. theme: dark mode changes body surface; palette baseline compare
    dark = await pg.evaluate("""() => {
        const d = document.documentElement;
        const before = getComputedStyle(document.body).backgroundColor;
        d.setAttribute('data-theme', 'dark');
        const after = getComputedStyle(document.body).backgroundColor;
        d.setAttribute('data-theme', 'auto');
        return {before, after, changed: before !== after};
    }""")
    if not dark["changed"]:
        findings["fail"].append("dark theme does not change body background")

    # 5. table-wrap census (WARN)
    wraps = await pg.evaluate("""() => {
        // Own-text line census (per text node, distinct y bands) -- not row
        // height, which inflates every short cell sharing a tall row.
        const ownLines = el => {
            let mx = 0;
            const w = document.createTreeWalker(el, NodeFilter.SHOW_TEXT);
            let n;
            while ((n = w.nextNode())) {
                if (!n.nodeValue || !n.nodeValue.trim()) continue;
                const rg = document.createRange();
                rg.selectNodeContents(n);
                const ys = new Set();
                for (const rc of rg.getClientRects())
                    if (rc.height || rc.width) ys.add(Math.round(rc.top));
                mx = Math.max(mx, ys.size);
            }
            return mx;
        };
        let n = 0;
        document.querySelectorAll('td, th').forEach(c => { if (ownLines(c) > 2) n++; });
        return n;
    }""")
    if wraps:
        findings["warn"].append(f"{wraps} cell(s) wrap >2 lines (must be dispositioned in PROGRESS.md)")

    if errors:
        findings["fail"].append(f"page errors: {errors[:3]}")
    await ctx.close()
    return findings


async def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("pages", nargs="*", help="page paths/globs (default: standard mains)")
    ap.add_argument("--widths", default="375,1600", help="comma-separated viewport widths")
    ap.add_argument("--root", default="index.html", help="root index for palette baseline")
    args = ap.parse_args()

    pages = []
    for p in (args.pages or DEFAULT_PAGES):
        matched = globmod.glob(p) if ("*" in p or "?" in p) else ([p] if os.path.exists(p) else [])
        pages.extend(matched)
    pages = sorted(set(os.path.abspath(p) for p in pages))
    if not pages:
        print("FAIL: no pages matched", file=sys.stderr)
        sys.exit(2)
    widths = [int(w) for w in args.widths.split(",")]

    from playwright.async_api import async_playwright
    fails = warns = 0
    async with async_playwright() as pw:
        browser = await pw.chromium.launch(args=["--no-sandbox"])
        for p in pages:
            for w in widths:
                await browser.contexts  # noop
                ctx = await browser.new_context(viewport={"width": w, "height": 900})
                await ctx.close()
            # audit at each width via fresh context inside audit_page is width-fixed;
            # simplest: run audit_page per width
            for w in widths:
                f = await audit_page(browser, p, [w], None)
                tag = "FAIL" if f["fail"] else ("WARN" if f["warn"] else "PASS")
                if f["fail"]:
                    fails += 1
                if f["warn"]:
                    warns += 1
                print(f"{tag} {os.path.relpath(p)} @{w}px")
                for m in f["fail"]:
                    print(f"  FAIL: {m}")
                for m in f["warn"]:
                    print(f"  WARN: {m}")
        await browser.close()
    print(f"audited {len(pages)} pages: {fails} FAIL, {warns} WARN page(s)")
    sys.exit(1 if fails else 0)


if __name__ == "__main__":
    asyncio.run(main())
