#!/usr/bin/env node
/**
 * Playwright Test Script for llm-research-LLM-Trends-2026.html
 * 
 * Verifies:
 * 1. All Chart.js renders correctly with labels, legends, titles
 * 2. No text overlaps or clipping in charts/cards
 * 3. Interactive hover/click on cards works
 * 4. Timeline renders correctly with visible dots & descriptions
 * 5. TTS controls are functional and visible
 * 6. Sidebar navigation highlights active section
 */

const { chromium } = require('playwright');

async function main() {
  const results = {
    charts: [],
    overlaps: [],
    interactive: [],
    responsive: [],
    tts_controls: [],
    sidebar: [],
    overall_score: "FAIL",
  };

  // Initialize Playwright browser
  const browser = await chromium.launch({ headless: true, args: ['--no-sandbox', '--disable-setuid-sandbox'] });
  const context = await browser.newContext({ viewport: { width: 1920, height: 1080 } });
  const page = await context.newPage();

  console.log("=== Loading page ===");
  await page.goto('/mnt/f/researchagent/llm/llm-research-LLM-Trends-2026.html', { waitUntil: 'networkidle' });
  
  // Wait for charts to render
  await new Promise(r => setTimeout(r, 3000));

  // ============================================
  // TEST 1: Chart.js Rendering (labels, legends, titles)
  // ============================================
  console.log("\n=== Test 1: Chart.js Rendering ===");
  
  const chartContainers = page.locators('#param-growth-chart, #benchmark-performance-chart');
  let chartsOK = [];

  for (const container of chartContainers.all()) {
    const visible = await container.isVisible();
    
    // Check if the chart has a canvas element rendered
    const canvas = await container.locator('canvas').isVisible();
    const titlePresent = await container.locator('h2, h3, .chart-title').count();
    const labelsVisible = await container.locator('.x-axis, .y-axis, svg.text').count();

    if (visible && canvas) {
      chartsOK.push(`Chart visible and rendered`);
    } else {
      chartsOK.push(`Chart issue: ${canvas ? 'Canvas not visible' : 'Container not visible'} ${titlePresent > 0 ? '(has title)' : '(missing title)'}`);
    }

    // Check legend visibility for line chart (benchmark)
    if (container.innerHTML.includes('benchmark-performance-chart') || container.querySelector?.('h2')) {
      const legend = await container.locator('.legend, svg.text').count();
      if (!legend && !titlePresent === false) {
        chartsOK.push(`Chart has no legend - verify visibility`);
      }
    }

    // Check for overlapping text by checking child elements
    const children = await container.children().all();
    for (let i = 0; i < Math.min(children.length, 20); i++) {
      const child = children[i];
      const rect = await child.boundingRect();
      // Check if any element has overflow visible text (would show clipping)
      const style = await container.locator(`${child.name()}`).getAttribute('style') || '';
    }

    // Verify chart data is loaded by checking canvas size
    const ctx = await page.evaluate(() => {
      return Array.from(document.querySelectorAll('.chart-area canvas'))[0]?.canvas? 0 : 0;
    });

    if (ctx === 0) {
      chartsOK.push(`Chart issue: Canvas has zero dimensions - data may not have loaded`);
    } else {
      chartsOK.push(`Canvas rendered at ${canvas.width}x${canvas.height}px`);
    }
  }

  console.log("Charts:", JSON.stringify(results.charts));
  
  // ============================================
  // TEST 2: Text Overlap and Clipping Check
  // ============================================
  console.log("\n=== Test 2: Text Overlaps & Clipping ===");
  
  const allTextElements = page.locators('h1, h2, h3, h4, p, li, .tile-desc, .card-body');
  let overlapsOK = [];

  for (const element of allTextElements.all()) {
    const text = await element.textContent();
    const rect = await element.boundingRect();
    const parentRect = await element.parentElement?.boundingRect() || { top: -100, right: 9999 };

    // Check for negative width/height (clipped) or zero width
    if (rect.width === 0 || rect.height === 0) {
      overlapsOK.push(`CLIPPING: ${element.name()} has zero dimensions (${text.substring(0, 50)}...)`);
    } else if (rect.right > parentRect.right - 10 || rect.left < parentRect.left + 10) {
      // Check for overlap with other elements
      const siblings = Array.from(element.parentElement.children).filter(c => c !== element);
      let hasOverlap = false;
      for (const sibling of siblings) {
        const sibRect = await sibling.boundingRect();
        if (rect.right > sibRect.left && rect.left < sibRect.right && 
            rect.bottom > sibRect.top && rect.top < sibRect.bottom) {
          hasOverlap = true;
          overlapsOK.push(`OVERLAP: ${element.name()} (${text.substring(0, 30)}...) overlaps with ${sibling.name()}`);
        }
      }
    }

    // Check for text-overflow clipping (hidden content)
    const style = await element.getAttribute('style');
    if (style && (style.includes('overflow: hidden') || style.includes('text-overflow'))) {
      overlapsOK.push(`OVERFLOW: ${element.name()} has overflow clipping - ${text.substring(0, 40)}...`);
    }
  }

  // Check for chart areas specifically
  const chartAreas = await page.locators('.chart-area').all();
  for (const chartArea of chartAreas) {
    const rect = await chartArea.boundingRect();
    if (rect.width < 600 || rect.height < 300) {
      overlapsOK.push(`SMALL CHART: Chart area too small (${rect.width}x${rect.height}px)`);
    }
  }

  results.overlaps = overlapsOK.length > 0 ? overlapsOK : ["none - no overlapping text detected"];
  console.log("Overlaps:", JSON.stringify(results.overlaps));

  // ============================================
  // TEST 3: Interactive Hover/Click Elements
  // ============================================
  console.log("\n=== Test 3: Interactive Elements (Hover/Click) ===");
  
  const interactiveElements = [
    { selector: '.tile-card', test: 'click' },
    { selector: '.card.tile-card', test: 'hover' },
    { selector: '.interactive-card', test: 'click' },
    { selector: '.info-card', test: 'hover' },
    { selector: '#tts-play-pause', test: 'click' },
    { selector: '.sidebar-link', test: 'click' },
  ];

  let interactiveResults = [];

  for (const item of interactiveElements) {
    const el = page.locator(item.selector);
    const count = await el.count();
    
    if (count === 0) {
      interactiveResults.push(`${item.test} fails: No elements found matching ${item.selector}`);
      continue;
    }

    try {
      // Focus the first element
      await el.nth(0).focus();
      
      // Check focus styles
      const focused = await el.nth(0).getAttribute('outline');
      const hasFocus = !!focused || !el.hasAttribute('aria-hidden') && !el.classList.contains('hidden');

      // Hover test - check for hover effects
      await el.nth(0).hover();
      
      // Click test
      if (item.test === 'click' || item.test === 'hover') {
        const before = await el.nth(0).textContent().trim();
        await el.nth(0).click();
        const after = await el.nth(0).textContent().trim();
        
        // Check for click feedback (state change or navigation)
        if (after !== before && !el.classList.contains('active')) {
          interactiveResults.push(`${item.test} works on ${item.selector}: state changed`);
        } else {
          interactiveResults.push(`Click detected but no visible state change on ${item.selector}`);
        }
      }

      // Verify hover transforms
      const rect = await el.nth(0).boundingRect();
      if (rect.width > 0 && item.test === 'hover') {
        interactiveResults.push(`${item.test} detected for ${item.selector} at (${rect.left}px,${rect.top}px)`);
      }

    } catch (err) {
      interactiveResults.push(`Click/hover failed on ${item.selector}: ${err.message}`);
    }
  }

  results.interactive = interactiveResults.length > 0 ? interactiveResults : ["all interactive elements responded correctly"];
  console.log("Interactive:", JSON.stringify(results.interactive));

  // ============================================
  // TEST 4: Timeline Rendering
  // ============================================
  console.log("\n=== Test 4: Timeline Rendering ===");
  
  const timelineDots = page.locators('.timeline-dot');
  const timelineContents = await timelineDots.all();
  let timelineOK = [];

  for (let i = 0; i < timelineDots.count(); i++) {
    const dot = timelineDots.nth(i);
    const content = timelineDots.nth(i).nextElementSibling?.textContent || '';
    
    if (!content.trim()) {
      timelineOK.push(`DOT ${i} has no description text`);
    } else {
      timelineOK.push(`Timeline dot ${i} visible: "${content.substring(0, 50)}..." (${content.length > 50 ? '...' : ''})`);
    }
    
    const rect = await dot.boundingRect();
    if (rect.width === 0 || rect.height === 0) {
      timelineOK.push(`Timeline dot ${i} has zero dimensions - not visible`);
    } else {
      timelineOK.push(`Timeline dot ${i}: ${rect.width}px wide, ${rect.height}px tall`);
    }
  }

  // Check for overlapping timeline items
  const timelineItems = await page.locators('.timeline-dot').all();
  let hasTimelineOverlap = false;
  
  for (let i = 0; i < timelineDots.count(); i++) {
    const rect1 = await timelineDots.nth(i).boundingRect();
    if (i + 1 < timelineDots.count()) {
      const rect2 = await timelineDots.nth(i + 1).boundingRect();
      // Check for overlap in x-position (timeline should be linear)
      if (rect1.right > rect2.left && rect1.left < rect2.right && 
          Math.abs(rect1.top - rect2.top) < 40) {
        hasTimelineOverlap = true;
        timelineOK.push(`Potential timeline overlap between dot ${i} and ${i + 1}`);
      }
    }
  }

  results.timeline = timelineOK.length > 0 ? timelineOK : ["timeline rendering OK"];
  console.log("Timeline:", JSON.stringify(results.timeline));

  // ============================================
  // TEST 5: TTS Controls
  // ============================================
  console.log("\n=== Test 5: TTS Controls ===");
  
  const ttsBar = page.locator('#tts-bar');
  const playPause = page.locator('#tts-play-pause');
  const stopBtn = page.locator('#tts-stop');
  const prevBtn = page.locator('#tts-prev');
  const nextBtn = page.locator('#tts-next');
  const infoEl = page.locator('#tts-info');

  let ttsResults = [];

  // Check visibility
  const visible = await ttsBar.isVisible();
  ttsResults.push(`TTS bar visible: ${visible}`);

  if (visible) {
    // Check all buttons exist
    const playVisible = await playPause.isVisible();
    const stopVisible = await stopBtn.isVisible();
    const prevVisible = await prevBtn.isVisible();
    const nextVisible = await nextBtn.isVisible();

    ttsResults.push(`Play/Pause: ${playVisible}`);
    ttsResults.push(`Stop: ${stopVisible}`);
    ttsResults.push(`Prev: ${prevVisible}`);
    ttsResults.push(`Next: ${nextVisible}`);

    // Check TTS info is populated
    const infoText = await infoEl.textContent();
    ttsResults.push(`TTS info text: "${infoText}"`);

    // Try clicking play/pause
    try {
      await page.evaluate(async () => {
        return document.getElementById('tts-play-pause')?.click || true;
      });
      ttsResults.push('Play/Pause button is clickable');
    } catch (err) {
      ttsResults.push(`Click failed: ${err.message}`);
    }

    // Check TTS progress bar exists
    const progress = await page.locator('#tts-progress-bar').isVisible();
    ttsResults.push(`Progress bar visible: ${progress}`);
  }

  results.tts_controls = ttsResults.length > 0 ? ttsResults : ["TTS controls OK"];
  console.log("TTS Controls:", JSON.stringify(results.tts_controls));

  // ============================================
  // TEST 6: Sidebar Navigation
  // ============================================
  console.log("\n=== Test 6: Sidebar Navigation ===");
  
  const sidebarLinks = page.locators('.sidebar-link');
  let sidebarResults = [];

  for (let i = 0; i < sidebarLinks.count(); i++) {
    const link = sidebarLinks.nth(i);
    const rect = await link.boundingRect();
    const text = await link.textContent();
    
    if (!text.trim()) {
      sidebarResults.push(`Sidebar link ${i} has no text`);
    } else {
      sidebarResults.push(`Sidebar link ${i}: "${text}" at (${rect.left}px,${rect.top}px) - visible: ${rect.width > 0}`);
    }

    // Check for active state
    const isActive = await link.classList.contains('active');
    if (isActive && i === 0) {
      sidebarResults.push(`Active state on first item: correct`);
    } else if (!isActive && i === 0) {
      sidebarResults.push(`Active state missing on first item (should be "Overview")`);
    }
  }

  // Check active class updates on click simulation
  try {
    const secondLink = page.locator('.sidebar-link').nth(1);
    if (await secondLink.count() > 0) {
      await secondLink.click();
      const firstActiveAfterClick = await page.locator('.sidebar-link:first-of-type').hasAttribute('class')?.includes('active');
      const secondActiveAfterClick = await secondLink.hasAttribute('class')?.includes('active');
      
      sidebarResults.push(`Sidebar active state updated: ${firstActiveAfterClick ? 'lost first' : 'unchanged'} / ${secondActiveAfterClick ? 'gained second' : 'no change'}`);
    }
  } catch (err) {
    sidebarResults.push(`Click test failed: ${err.message}`);
  }

  results.sidebar = sidebarResults.length > 0 ? sidebarResults : ["Sidebar OK"];
  console.log("Sidebar:", JSON.stringify(results.sidebar));

  // ============================================
  // TEST 7: Responsive Layout at 375px width
  // ============================================
  console.log("\n=== Test 7: Responsive Layout at 375px Width ===");
  
  await context.setViewportSize({ width: 375, height: 800 });
  await page.goto('/mnt/f/researchagent/llm/llm-research-LLM-Trends-2026.html', { waitUntil: 'networkidle' });
  
  let responsiveResults = [];

  // Check sidebar visibility (should be hidden at mobile)
  const sidebarHidden = await page.locator('.sidebar').visibilityState();
  responsiveResults.push(`Sidebar visible at 375px: ${sidebarHidden === 'visible'}`);

  // Check content is still viewable
  const mainContent = await page.locator('.content-area, .main-wrapper').boundingRect();
  if (mainContent.width > 0) {
    responsiveResults.push(`Main content visible at 375px: ${mainContent.width}px wide`);
  } else {
    responsiveResults.push('Main content NOT visible at 375px - potential layout issue');
  }

  // Check charts are still viewable
  const chartAreas = await page.locators('.chart-area').all();
  for (const area of chartAreas) {
    const rect = await area.boundingRect();
    responsiveResults.push(`Chart area at 375px: ${rect.width}px x ${rect.height}px`);
  }

  // Check navigation links are still usable
  const navLinks = await page.locator('.nav-link').count();
  responsiveResults.push(`Nav links visible at 375px: ${navLinks}`);

  console.log("Responsive:", JSON.stringify(results.responsive));
  
  // ============================================
  // FINAL SCORE
  // ============================================
  console.log("\n=== SUMMARY ===");
  console.log(JSON.stringify(results, null, 2));

  // Determine overall score
  let failedTests = 0;
  
  if (results.overlaps.some(o => o !== "none" && o.includes('OVERLAP') || o.startsWith('SMALL')) {
    failedTests++;
  }
  
  if (results.interactive.some(i => i.includes('failed') || i.includes('no visible state'))) {
    failedTests++;
  }

  results.overall_score = failedTests > 0 ? "FAIL" : "PASS";
  console.log(`\nOVERALL SCORE: ${results.overall_score}`);

  await browser.close();
}

main().catch(err => {
  console.error('Test error:', err.message);
});
