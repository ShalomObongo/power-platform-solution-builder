#!/usr/bin/env node

import fs from 'node:fs/promises';
import path from 'node:path';
import { chromium } from 'playwright-core';

const CDP_URL = process.env.POWERAPP_CDP_URL || 'http://127.0.0.1:9223';
const OUTPUT_ROOT =
  process.env.POWERAPP_CAPTURE_OUTPUT || path.resolve(process.cwd(), 'output/playwright/powerapp-captures');
const OUTER_HEIGHT = Number(process.env.POWERAPP_OUTER_HEIGHT || 894);
const OUTER_TOP = Number(process.env.POWERAPP_WINDOW_TOP || 30);
const DEFAULT_DATE_OFFSET = Number(process.env.POWERAPP_FUTURE_DATE_OFFSET || 5);

function usage() {
  console.error('Usage: node powerapp_live_capture.js <capture-plan.json>');
  process.exit(1);
}

function timestampSlug(date = new Date()) {
  const pad = (value) => String(value).padStart(2, '0');
  return [
    date.getFullYear(),
    pad(date.getMonth() + 1),
    pad(date.getDate()),
    '-',
    pad(date.getHours()),
    pad(date.getMinutes()),
    pad(date.getSeconds()),
  ].join('');
}

function outerWidthForAppWidth(width) {
  return width + 12;
}

function buildDatePickerLabel(daysAhead) {
  const target = new Date();
  target.setHours(0, 0, 0, 0);
  target.setDate(target.getDate() + daysAhead);
  return target
    .toLocaleDateString('en-US', {
      weekday: 'short',
      month: 'short',
      day: 'numeric',
      year: 'numeric',
    })
    .replace(/,/g, '');
}

function asRegExp(pattern, flags) {
  return new RegExp(pattern, flags || undefined);
}

function interpolate(value, runtime) {
  if (typeof value !== 'string') {
    return value;
  }
  return value.replace(/\{\{([a-zA-Z0-9_]+)\}\}/g, (_match, key) => {
    if (Object.prototype.hasOwnProperty.call(runtime, key)) {
      return String(runtime[key]);
    }
    return '';
  });
}

async function ensureDir(dirPath) {
  await fs.mkdir(dirPath, { recursive: true });
}

async function readPlan(planPath) {
  const text = await fs.readFile(planPath, 'utf8');
  return JSON.parse(text);
}

async function waitForAppFrame(page, readyText) {
  const iframeLocator = page.locator('iframe#fullscreen-app-host');
  await iframeLocator.waitFor({ state: 'visible', timeout: 120000 });
  const handle = await iframeLocator.elementHandle();
  if (!handle) {
    throw new Error('Power Apps host iframe handle could not be resolved.');
  }

  const deadline = Date.now() + 120000;
  while (Date.now() < deadline) {
    const frame = await handle.contentFrame();
    if (frame) {
      try {
        await frame.getByText(readyText, { exact: true }).waitFor({ timeout: 4000 });
        return frame;
      } catch (_error) {
        // The app is still booting.
      }
    }
    await page.waitForTimeout(1000);
  }

  throw new Error(`Timed out waiting for ready text "${readyText}" inside the app frame.`);
}

async function getMetrics(page, appFrame) {
  const iframeBox = await page.locator('iframe#fullscreen-app-host').boundingBox();
  const windowMetrics = await page.evaluate(() => ({
    innerWidth: window.innerWidth,
    innerHeight: window.innerHeight,
    devicePixelRatio: window.devicePixelRatio,
  }));
  const scrollMetrics = await appFrame.evaluate(() => {
    const element = document.querySelector('#publishedCanvasContainer');
    if (!element) {
      return null;
    }
    return {
      clientWidth: element.clientWidth,
      clientHeight: element.clientHeight,
      scrollHeight: element.scrollHeight,
      scrollTop: element.scrollTop,
    };
  });
  return { iframeBox, windowMetrics, scrollMetrics };
}

async function setAppScroll(appFrame, position) {
  return appFrame.evaluate((nextPosition) => {
    const element = document.querySelector('#publishedCanvasContainer');
    if (!element) {
      throw new Error('publishedCanvasContainer was not found.');
    }
    element.scrollTop = nextPosition === 'bottom' ? element.scrollHeight : 0;
    return {
      clientHeight: element.clientHeight,
      scrollHeight: element.scrollHeight,
      scrollTop: element.scrollTop,
    };
  }, position);
}

async function saveFrameShot(page, filePath) {
  await page.locator('iframe#fullscreen-app-host').screenshot({ path: filePath });
}

async function resizeWindow(context, page, appWidth) {
  const cdp = await context.newCDPSession(page);
  const info = await cdp.send('Browser.getWindowForTarget');
  await cdp.send('Browser.setWindowBounds', {
    windowId: info.windowId,
    bounds: {
      left: 0,
      top: OUTER_TOP,
      width: outerWidthForAppWidth(appWidth),
      height: OUTER_HEIGHT,
    },
  });
  return cdp;
}

function resolveName(step, runtime) {
  if (step.nameRegex) {
    return asRegExp(interpolate(step.nameRegex, runtime), step.regexFlags);
  }
  if (step.name) {
    return interpolate(step.name, runtime);
  }
  return undefined;
}

function resolveLocator(frame, step, runtime) {
  if (step.locator === 'text') {
    return frame.getByText(interpolate(step.text, runtime), { exact: step.exact !== false });
  }
  if (step.locator === 'label') {
    return frame.getByLabel(interpolate(step.label, runtime), { exact: step.exact !== false });
  }
  if (step.locator === 'role') {
    const name = resolveName(step, runtime);
    return frame.getByRole(step.role, name ? { name, exact: step.exact !== false } : undefined);
  }
  throw new Error(`Unsupported locator type "${step.locator}".`);
}

async function captureScreen(page, appFrame, outputDir, manifest, runtime, screenName, stateName) {
  const fileName = `${String(runtime.width)}-${screenName}-${stateName}.png`;
  const filePath = path.join(outputDir, fileName);
  await saveFrameShot(page, filePath);
  manifest.captures.push({
    width: runtime.width,
    screen: screenName,
    state: stateName,
    filePath,
    metrics: await getMetrics(page, appFrame),
  });
  console.log(`saved ${filePath}`);
}

async function executeStep(page, appFrame, outputDir, manifest, runtime, step) {
  switch (step.type) {
    case 'wait': {
      await page.waitForTimeout(Number(step.ms || 500));
      return;
    }
    case 'waitText': {
      await appFrame
        .getByText(interpolate(step.text, runtime), { exact: step.exact !== false })
        .waitFor({ timeout: Number(step.timeoutMs || 120000) });
      return;
    }
    case 'click': {
      const locator = resolveLocator(appFrame, step, runtime);
      const target = step.first ? locator.first() : locator;
      await target.click();
      return;
    }
    case 'fill': {
      const locator = resolveLocator(appFrame, step, runtime);
      const target = step.first ? locator.first() : locator;
      await target.fill(interpolate(step.value, runtime));
      return;
    }
    case 'scroll': {
      await setAppScroll(appFrame, step.position || 'top');
      if (step.waitMs) {
        await page.waitForTimeout(Number(step.waitMs));
      }
      return;
    }
    case 'capture': {
      await captureScreen(
        page,
        appFrame,
        outputDir,
        manifest,
        runtime,
        interpolate(step.screen, runtime),
        interpolate(step.state || 'default', runtime)
      );
      return;
    }
    case 'captureScrollable': {
      await setAppScroll(appFrame, 'top');
      await page.waitForTimeout(Number(step.waitMs || 600));
      await captureScreen(
        page,
        appFrame,
        outputDir,
        manifest,
        runtime,
        interpolate(step.screen, runtime),
        'top'
      );
      const scrollState = await setAppScroll(appFrame, 'bottom');
      if (scrollState.scrollHeight > scrollState.clientHeight + Number(step.bottomThreshold || 8)) {
        await page.waitForTimeout(Number(step.waitMs || 600));
        await captureScreen(
          page,
          appFrame,
          outputDir,
          manifest,
          runtime,
          interpolate(step.screen, runtime),
          'bottom'
        );
      }
      return;
    }
    case 'evaluate': {
      const code = interpolate(step.code, runtime);
      await appFrame.evaluate(
        ({ source, locals }) => {
          const fn = new Function('locals', source);
          return fn(locals);
        },
        { source: code, locals: runtime }
      );
      return;
    }
    default:
      throw new Error(`Unsupported step type "${step.type}".`);
  }
}

async function runWidth(browser, outputDir, manifest, plan, width, mode, runtimeBase) {
  const context = browser.contexts()[0];
  const page = await context.newPage();
  await resizeWindow(context, page, width);
  await page.goto(plan.appUrl, { waitUntil: 'domcontentloaded', timeout: 120000 });
  await page.waitForTimeout(Number(plan.initialWaitMs || 5000));
  const appFrame = await waitForAppFrame(page, plan.readyText);
  const runtime = {
    ...runtimeBase,
    width,
    mode,
  };

  try {
    const sequence = plan.sequences?.[mode];
    if (!Array.isArray(sequence)) {
      throw new Error(`Plan does not define a "${mode}" sequence.`);
    }

    for (const step of sequence) {
      await executeStep(page, appFrame, outputDir, manifest, runtime, step);
    }
  } finally {
    await page.close();
  }
}

async function main() {
  const planPath = process.argv[2];
  if (!planPath) {
    usage();
  }

  const absolutePlanPath = path.resolve(process.cwd(), planPath);
  const plan = await readPlan(absolutePlanPath);
  const envWidths = (process.env.POWERAPP_WIDTHS || '')
    .split(',')
    .map((value) => Number(value.trim()))
    .filter((value) => Number.isFinite(value) && value > 0);
  const planWidths = Array.isArray(plan.widths)
    ? plan.widths.filter((value) => Number.isFinite(value) && value > 0)
    : [];
  const normalizedWidths =
    envWidths.length > 0 ? envWidths : planWidths.length > 0 ? planWidths : [1366, 1024, 768];
  const runId = timestampSlug();
  const outputDir = path.join(OUTPUT_ROOT, runId);
  await ensureDir(outputDir);

  const runtimeBase = {
    stamp: timestampSlug(),
    dateLabel: buildDatePickerLabel(Number(plan.dateOffsetDays || DEFAULT_DATE_OFFSET)),
    planName: plan.name || 'powerapp-live-qa',
  };

  const browser = await chromium.connectOverCDP(CDP_URL, { timeout: 120000 });
  const manifest = {
    runId,
    planPath: absolutePlanPath,
    cdpUrl: CDP_URL,
    appUrl: plan.appUrl,
    widths: normalizedWidths,
    outputDir,
    captures: [],
  };

  try {
    for (let index = 0; index < normalizedWidths.length; index += 1) {
      const width = normalizedWidths[index];
      const mode =
        plan.widthModes?.[String(width)] ||
        plan.widthModes?.[width] ||
        (index === 0 ? 'submit' : 'readonly');
      await runWidth(browser, outputDir, manifest, plan, width, mode, runtimeBase);
    }
  } finally {
    try {
      await browser.close();
    } catch (_error) {
      // Closing a CDP session can fail harmlessly.
    }
  }

  const manifestPath = path.join(outputDir, 'manifest.json');
  await fs.writeFile(manifestPath, JSON.stringify(manifest, null, 2));
  console.log(`wrote ${manifestPath}`);
}

main().catch((error) => {
  console.error(error);
  process.exit(1);
});
