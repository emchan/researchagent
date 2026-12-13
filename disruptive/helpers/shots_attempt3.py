#!/usr/bin/env python3
"""Screenshot-verify key states at 375/1600 after attempt-3 regeneration:
exec-summary Table 1 breakout, Figure 1 horizon chart, hover-expanded detail bar,
wide findings table with frozen header, ig-detail-bar shown state. Run from repo root."""
import os
from playwright.sync_api import sync_playwright

URL = "file:///content/disruptive/index.html"
OUT = "/tmp/opencode/shots-attempt3"
os.makedirs(OUT, exist_ok=True)

with sync_playwright() as pw:
    browser = pw.chromium.launch()
    for w in (375, 1600):
        page = browser.new_page(viewport={"width": w, "height": 900})
        page.goto(URL)
        page.wait_for_timeout(600)

        # 1. exec-summary Table 1 breakout (first table inside #executive-summary)
        el = page.query_selector("#executive-summary table")
        if el:
            el.scroll_into_view_if_needed()
            page.wait_for_timeout(250)
            page.screenshot(path=f"{OUT}/table1-{w}.png")

        # 2. Figure 1 horizon chart
        el = page.query_selector("#horizon-svg")
        if el:
            el.scroll_into_view_if_needed()
            page.wait_for_timeout(250)
            page.screenshot(path=f"{OUT}/fig1-{w}.png")

        # 3. hover-expanded detail bar (real mouse hover over a horizon dot)
        dots = page.query_selector_all("#horizon-svg circle")
        if dots:
            dots[min(1, len(dots) - 1)].scroll_into_view_if_needed()
            page.wait_for_timeout(200)
            dots[min(1, len(dots) - 1)].hover()
            page.wait_for_timeout(350)
            page.screenshot(path=f"{OUT}/hover-{w}.png")

        # 4. wide findings table with frozen header (scroll page so sticky header engages)
        tbl = page.query_selector("#findings-table")
        if tbl:
            tbl.scroll_into_view_if_needed()
            page.mouse.wheel(0, 200)
            page.wait_for_timeout(300)
            page.screenshot(path=f"{OUT}/wide-table-{w}.png")

        # 5. ig-detail-bar shown state: click an infographic item (data-id or dot in ig-svgwrap)
        item = page.query_selector("[data-id]") or page.query_selector(".ig-svgwrap circle") or page.query_selector(".ig-svgwrap svg")
        if item:
            item.scroll_into_view_if_needed()
            try:
                item.click()
            except Exception:
                pass
            page.wait_for_timeout(350)
            page.screenshot(path=f"{OUT}/igbar-{w}.png")
        page.close()
    browser.close()
print("shots written to", OUT)
print(sorted(os.listdir(OUT)))
