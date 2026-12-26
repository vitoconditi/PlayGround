#!/usr/bin/env bash
set -euo pipefail

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
: "${CAPTURE_URL:?Set CAPTURE_URL to the exact preview URL}"
: "${CAPTURE_DIR:?Set CAPTURE_DIR to an evidence directory}"
case "$(realpath -m "$CAPTURE_DIR")/" in
  "$PROJECT_DIR/"*) echo "Capture evidence must be outside the project source." >&2; exit 1 ;;
esac
export CAPTURE_URL CAPTURE_DIR
/usr/bin/time -p mkdir -p "$CAPTURE_DIR"
/usr/bin/time -p node --input-type=module <<'NODE'
import { createRequire } from 'node:module';
import { readFileSync, mkdirSync } from 'node:fs';
import { join } from 'node:path';

const runtime = join(process.env.HOME, '.local/share/omgithub-playwright');
const require = createRequire(join(runtime, 'package.json'));
const transient = error => Object.assign(error instanceof Error ? error : new Error(String(error)), { exitCode: 75 });
const defect = error => Object.assign(error instanceof Error ? error : new Error(String(error)), { exitCode: 1 });
let browser;
let exitCode = 0;
try {
  if (!process.env.CAPTURE_URL || !process.env.CAPTURE_DIR) throw defect(new Error('CAPTURE_URL and CAPTURE_DIR are required.'));
  const url = process.env.CAPTURE_URL;
  const output = process.env.CAPTURE_DIR;
  mkdirSync(output, { recursive: true });
  const configPath = join(runtime, process.platform === 'darwin' ? 'metal.json' : 'linux.json');
  let config;
  try { config = JSON.parse(readFileSync(configPath, 'utf8')); }
  catch (error) { throw transient(new Error(`Browser runtime configuration is unavailable: ${error.message}`)); }
  if (process.platform === 'linux') {
    try { process.env.DISPLAY ||= ':' + readFileSync(join(runtime, 'display'), 'utf8').trim(); }
    catch (error) { throw transient(new Error(`Browser display is unavailable: ${error.message}`)); }
  }
  let chromium;
  try { ({ chromium } = require('playwright')); }
  catch (error) { throw transient(new Error(`Playwright is unavailable: ${error.message}`)); }
  try { browser = await chromium.launch({ ...config.browser.launchOptions, timeout: 30000 }); }
  catch (error) { throw transient(new Error(`Could not launch capture browser: ${error.message}`)); }

  for (const [name, width, height] of [['desktop', 1280, 800], ['mobile', 390, 844]]) {
    let page;
    try { page = await browser.newPage({ viewport: { width, height }, deviceScaleFactor: 1 }); }
    catch (error) { throw transient(new Error(`Could not create ${name} page: ${error.message}`)); }
    page.setDefaultTimeout(30000);
    const failures = [];
    page.on('pageerror', error => failures.push(`JavaScript error: ${error.message}`));
    page.on('response', response => {
      try {
        if (response.status() >= 400 && new URL(response.url()).origin === new URL(url).origin) {
          failures.push(`HTTP ${response.status()} from preview: ${response.url()}`);
        }
      } catch {}
    });
    let response;
    try { response = await page.goto(url, { waitUntil: 'load', timeout: 45000 }); }
    catch (error) {
      await page.close().catch(() => {});
      throw transient(new Error(`Navigation to ${url} failed: ${error.message}`));
    }
    if (!response?.ok()) {
      const status = response?.status();
      await page.close().catch(() => {});
      if (!response || status === 408 || status === 429 || status >= 500) throw transient(new Error(`Temporary preview response: HTTP ${status ?? 'none'}`));
      throw defect(new Error(`Preview returned HTTP ${status}.`));
    }
    try {
      await page.locator(process.env.CAPTURE_READY_SELECTOR || 'body').waitFor({ state: 'visible', timeout: 30000 });
      await page.waitForFunction(() => document.fonts.status === 'loaded', { timeout: 30000 });
      const rendered = await page.evaluate(() => document.body.innerText.trim().length > 20 || [...document.querySelectorAll('canvas')].some(c => c.width > 0 && c.height > 0));
      if (!rendered) throw defect(new Error(`${name} view loaded but contains no rendered content.`));
      await page.waitForTimeout(900);
      if (failures.length) throw defect(new Error(`${name} view has rendering errors: ${failures.join('; ')}`));
      await page.screenshot({ path: join(output, `final-${name}.png`), fullPage: true, timeout: 30000 });
      console.log(`Captured ${name} (${width}×${height}) from ${url}`);
    } catch (error) {
      await page.close().catch(() => {});
      if (error.exitCode) throw error;
      if (error.name === 'TimeoutError' || !browser.isConnected()) throw transient(new Error(`${name} rendering timed out: ${error.message}`));
      throw defect(error);
    }
    await page.close().catch(error => { throw transient(new Error(`Could not close ${name} page: ${error.message}`)); });
  }
} catch (error) {
  console.error(error);
  exitCode = error.exitCode || 1;
} finally {
  if (browser) {
    try { await browser.close(); }
    catch (error) { console.error(`Could not close capture browser: ${error.message}`); if (!exitCode) exitCode = 75; }
  }
}
process.exitCode = exitCode;
NODE
