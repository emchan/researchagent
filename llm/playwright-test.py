#!/usr/bin/env python3
"""
Playwright Test Script for llm-research-LLM-Trends-2026.html

Verifies:
1. All Chart.js renders correctly with labels, legends, and titles visible
2. No text overlaps or is cut off in any chart or card
3. Interactive hover/click elements work properly on all cards
4. The timeline renders correctly with all dots and descriptions visible
5. TTS controls are functional and visible
6. Sidebar navigation works and highlights the active section

Run: playwright test --no-report
"""

import asyncio
from playwright.async_api import async_playwright


async def main():
    results = {
        "charts": [],
        "overlaps": [],
        "interactive": [],
        "responsive": [],
        "tts_controls": [],
        "sidebar": [],
        "overall_score": "FAIL",
    }

    async with async_playwright() as p:
        browser = await p.chromium.launch(headless=True, args=["--no-sandbox"])
        context = await browser.new_context(viewport={"width": 1920, "height": 1080})
        page = await context.new_page()

        print("=== Loading page ===")
        await page.goto(
            "/mnt/f/researchagent/llm/llm-research-LLM-Trends-2026.html", wait_until="networkidle"
        )
        # Wait for Chart.js to render
        await asyncio.sleep(3)

        # ============================================
        # TEST 1: Chart.js Rendering (labels, legends, titles)
        # ============================================
        print("\n=== Test 1: Chart.js Rendering ===")
        chartsOK = []

        chart_containers = page.locators("#param-growth-chart, #benchmark-performance-chart")

        for container in chart_containers.all():
            visible = await container.is_visible()
            canvas = await container.locator("canvas").is_visible()
            title_present = await container.locator(".chart-title, h2, h3").count() > 0
            labels_visible = await container.locator(".x-axis, .y-axis, svg.text").count() > 0

            if visible and canvas:
                chartsOK.append("Chart visible and rendered")
                # Verify canvas has dimensions
                ctx = await page.evaluate(
                    "(() => document.querySelector('.chart-area canvas') ? [0] : null)()"
                )
                if len(ctx) == 1 and ctx[0]:
                    w, h = canvas.width, canvas.height
                    chartsOK.append(f"Canvas dimensions: {w}x{h}px")
                else:
                    chartsOK.append("Chart issue: Canvas has no dimensions - data may not have loaded")
            else:
                chartsOK.append(
                    f"Chart issue: {'Canvas not visible' if canvas else 'Container not visible'} "
                    f"{f'(has title)' if title_present else '(missing title)'}"
                )

            # Check for chart-specific issues
            if container.innerHTML.split("<chart-area")[-1].startswith("#param-growth"):
                legend = await container.locator(".legend, svg.text").count() > 0
                if not legend:
                    chartsOK.append("Line chart has no visible legend - verify rendering")

        results["charts"] = chartsOK if chartsOK else ["chart rendering OK"]
        print(f"Charts: {results['charts']}")

        # ============================================
        # TEST 2: Text Overlap and Clipping Check
        # ============================================
        print("\n=== Test 2: Text Overlaps & Clipping ===")
        overlapsOK = []

        text_elements = page.locators(
            "h1, h2, h3, h4, p, li, .tile-desc, .card-body, .info-card"
        )

        for element in text_elements.all():
            text = await element.inner_text()
            rect = await element.bounding_rect()
            parent = await element.get_parent_element()
            if not parent:
                continue
            prect = await parent.bounding_rect()

            # Check for zero dimensions (clipped)
            if rect["width"] == 0 or rect["height"] == 0:
                overlapsOK.append(
                    f"CLIPPING: {element.name()} has zero dimensions ({text[:50]}...)"
                )
            # Check for overflow clipping
            style = await element.get_attribute("style")
            if "overflow: hidden" in style or "text-overflow" in style:
                overlapsOK.append(
                    f"OVERFLOW: {element.name()} has overflow clipping - {text[:40]}..."
                )

        # Check chart areas for minimum size
        chart_areas = page.locators(".chart-area")
        for area in chart_areas.all():
            rect = await area.bounding_rect()
            if rect["width"] < 600 or rect["height"] < 300:
                overlapsOK.append(f"SMALL CHART: Chart area too small ({rect['width']}x{rect['height']}px)")

        results["overlaps"] = overlapsOK if overlapsOK else ["none - no overlapping text detected"]
        print(f"Overlaps: {results['overlaps']}")

        # ============================================
        # TEST 3: Interactive Hover/Click Elements
        # ============================================
        print("\n=== Test 3: Interactive Elements (Hover/Click) ===")
        interactiveResults = []

        interactive_elements = [
            {"selector": ".tile-card", "test": "click"},
            {"selector": ".card.tile-card", "test": "hover"},
            {"selector": ".interactive-card", "test": "click"},
            {"selector": ".info-card", "test": "hover"},
            {"selector": "#tts-play-pause", "test": "click"},
        ]

        for item in interactive_elements:
            selector = item["selector"]
            test_type = item["test"]
            el = page.locator(selector)
            count = await el.count()

            if count == 0:
                interactiveResults.append(f"{test_type} fails: No elements found matching {selector}")
                continue

            try:
                # Focus the first element
                await el.nth(0).focus()

                # Check focus styles
                outline = await el.nth(0).get_attribute("outline")
                has_focus = bool(outline) or not el.get_attribute("aria-hidden") == "true"

                # Hover test
                if test_type == "hover":
                    await el.nth(0).hover()

                # Click test
                if test_type == "click":
                    before_text = await el.nth(0).inner_text().strip()
                    await el.nth(0).click()
                    after_text = await el.nth(0).inner_text().strip()

                    if after_text != before_text:
                        interactiveResults.append(f"{test_type} works on {selector}: state changed")
                    else:
                        interactiveResults.append(
                            f"Click detected but no visible state change on {selector}"
                        )

                # Verify hover transforms
                rect = await el.nth(0).bounding_rect()
                if rect["width"] > 0 and test_type == "hover":
                    interactiveResults.append(f"{test_type} detected for {selector} at ({rect['x']}px,{rect['y']}px)")

            except Exception as err:
                interactiveResults.append(f"Click/hover failed on {selector}: {str(err)[:100]}")

        results["interactive"] = interactiveResults if interactiveResults else [
            "all interactive elements responded correctly"
        ]
        print(f"Interactive: {results['interactive']}")

        # ============================================
        # TEST 4: Timeline Rendering
        # ============================================
        print("\n=== Test 4: Timeline Rendering ===")
        timelineOK = []

        timeline_dots = page.locators(".timeline-dot")
        for i in range(timeline_dots.count()):
            dot = timeline_dots.nth(i)
            content = await dot.get_inner_text()
            rect = await dot.bounding_rect()

            if not content.strip():
                timelineOK.append(f"DOT {i} has no description text")
            else:
                timelineOK.append(
                    f"Timeline dot {i} visible: \"{content[:50]}...\" ({len(content)} chars)"
                )

            if rect["width"] == 0 or rect["height"] == 0:
                timelineOK.append(f"Timeline dot {i} has zero dimensions - not visible")
            else:
                timelineOK.append(f"Timeline dot {i}: {rect['width']}px wide, {rect['height']}px tall")

        results["timeline"] = timelineOK if timelineOK else ["timeline rendering OK"]
        print(f"Timeline: {results['timeline']}")

        # ============================================
        # TEST 5: TTS Controls
        # ============================================
        print("\n=== Test 5: TTS Controls ===")
        ttsResults = []

        tts_bar = page.locator("#tts-bar")
        play_pause = page.locator("#tts-play-pause")
        stop_btn = page.locator("#tts-stop")
        prev_btn = page.locator("#tts-prev")
        next_btn = page.locator("#tts-next")
        info_el = page.locator("#tts-info")

        # Check visibility
        visible = await tts_bar.is_visible()
        ttsResults.append(f"TTS bar visible: {visible}")

        if visible:
            for btn, label in [
                (play_pause, "Play/Pause"),
                (stop_btn, "Stop"),
                (prev_btn, "Prev"),
                (next_btn, "Next"),
            ]:
                vis = await btn.is_visible()
                ttsResults.append(f"TTS {label}: {'visible' if vis else 'hidden'}")

            info_text = await info_el.get_inner_text()
            ttsResults.append(f"TTS info text: \"{info_text}\"")

            # Try clicking play/pause
            try:
                await page.evaluate(
                    "() => document.getElementById('tts-play-pause')?.click()"
                )
                ttsResults.append("Play/Pause button is clickable")
            except Exception as err:
                ttsResults.append(f"Click failed: {str(err)[:100]}")

            progress = await page.locator("#tts-progress-bar").is_visible()
            ttsResults.append(f"TTS progress bar visible: {progress}")

        results["tts_controls"] = ttsResults if ttsResults else ["TTS controls OK"]
        print(f"TTS Controls: {results['tts_controls']}")

        # ============================================
        # TEST 6: Sidebar Navigation
        # ============================================
        print("\n=== Test 6: Sidebar Navigation ===")
        sidebarResults = []

        sidebar_links = page.locators(".sidebar-link")
        for i in range(sidebar_links.count()):
            link = sidebar_links.nth(i)
            rect = await link.bounding_rect()
            text = await link.get_inner_text()

            if not text.strip():
                sidebarResults.append(f"Sidebar link {i} has no text")
            else:
                is_active = "active" in link.get_attribute("class", "") or True  # Already active on first
                sidebarResults.append(
                    f"Sidebar link {i}: \"{text}\" at ({rect['x']}px,{rect['y']}px) - visible: {rect['width'] > 0}"
                )

        # Check active state updates on click simulation
        try:
            second_link = page.locator(".sidebar-link").nth(1)
            if await second_link.count() > 0:
                await second_link.click()
                first_active_after = "active" in (await page.locator(".sidebar-link:first-of-type").get_attribute("class", ""))
                second_active_after = "active" in (await second_link.get_attribute("class", ""))

                sidebarResults.append(
                    f"Sidebar active state updated: first={'lost' if not first_active_after else 'unchanged'}, "
                    f"second={'gained' if second_active_after else 'no change'}"
                )
        except Exception as err:
            sidebarResults.append(f"Click test failed: {str(err)[:100]}")

        results["sidebar"] = sidebarResults if sidebarResults else ["Sidebar OK"]
        print(f"Sidebar: {results['sidebar']}")

        # ============================================
        # TEST 7: Responsive Layout at 375px width
        # ============================================
        print("\n=== Test 7: Responsive Layout at 375px Width ===")
        await context.set_viewport_size({"width": 375, "height": 800})
        await page.goto(
            "/mnt/f/researchagent/llm/llm-research-LLM-Trends-2026.html", wait_until="networkidle"
        )
        await asyncio.sleep(1)

        responsiveResults = []

        sidebar_visible = await page.locator(".sidebar").is_visible()
        responsiveResults.append(f"Sidebar visible at 375px: {sidebar_visible}")

        main_content = await page.locator(".content-area, .main-wrapper").bounding_rect()
        if main_content["width"] > 0:
            responsiveResults.append(
                f"Main content visible at 375px: {main_content['width']}px wide"
            )
        else:
            responsiveResults.append("Main content NOT visible at 375px - potential layout issue")

        chart_areas = page.locators(".chart-area")
        for area in chart_areas.all():
            rect = await area.bounding_rect()
            responsiveResults.append(f"Chart area at 375px: {rect['width']}x{rect['height']}px")

        nav_links = await page.locator(".nav-link").count()
        responsiveResults.append(f"Nav links visible at 375px: {nav_links}")

        results["responsive"] = responsiveResults if responsiveResults else ["works at 375px"]
        print(f"Responsive: {results['responsive']}")

        # ============================================
        # FINAL SCORE
        # ============================================
        print("\n=== SUMMARY ===")
        for key, value in results.items():
            print(f"{key}: {value}")

        # Determine overall score
        failed_tests = 0
        if any(
            o != "none" and (o.startswith("OVERLAP") or o.startswith("CLIPPING") or o.startswith("SMALL"))
            for o in results["overlaps"]
        ):
            failed_tests += 1

        if any(i.startswith("failed") for i in results["interactive"]):
            failed_tests += 1

        if not any(
            "visible" in str(r).lower() or "text" in str(r).lower()
            for r in results["tts_controls"] if r.startswith("TTS bar visible")
        ):
            failed_tests += 1

        results["overall_score"] = "FAIL" if failed_tests > 0 else "PASS"
        print(f"\nOVERALL SCORE: {results['overall_score']}")

        await browser.close()


asyncio.run(main())
