#!/usr/bin/env bash
set -euo pipefail

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
: "${CAPTURE_URL:?Set CAPTURE_URL to the exact preview URL}"
: "${CAPTURE_DIR:?Set CAPTURE_DIR outside the project for capture evidence}"

case "$(cd "$CAPTURE_DIR" 2>/dev/null && pwd || realpath -m "$CAPTURE_DIR")" in
  "$PROJECT_DIR"|"$PROJECT_DIR"/*) echo 'CAPTURE_DIR must be outside the project source.' >&2; exit 1 ;;
esac

run_timed() {
  printf '+ '
  printf '%q ' "$@"
  printf '\n'
  /usr/bin/time -p "$@"
}
run_timed mkdir -p "$CAPTURE_DIR"

/usr/bin/time -p node <<'NODE'
const fs = require('node:fs');
const path = require('node:path');
const { createRequire } = require('node:module');
const { performance } = require('node:perf_hooks');
const output = process.env.CAPTURE_DIR;
const url = process.env.CAPTURE_URL;
const runtime = path.join(process.env.HOME, '.local/share/omgithub-playwright');
const timer = async (label, action) => {
  const start = performance.now();
  try { return await action(); }
  finally { console.log(`${label}: ${(performance.now()-start).toFixed(0)}ms`); }
};
const fail = (message, code=1) => { const error = new Error(message); error.exitCode = code; throw error; };
let browser;
(async () => {
  let chromium, config;
  try {
    const require = createRequire(path.join(runtime,'package.json'));
    ({ chromium } = require('playwright'));
    config = JSON.parse(fs.readFileSync(path.join(runtime,'linux.json'),'utf8'));
  } catch (error) {
    console.error(error);
    fail('Playwright capture infrastructure is unavailable.',75);
  }
  if (process.platform === 'linux' && !process.env.DISPLAY) {
    try { process.env.DISPLAY = ':' + fs.readFileSync(path.join(runtime,'display'),'utf8').trim(); }
    catch (error) { console.error(error); fail('Browser display is temporarily unavailable.',75); }
  }
  try {
    browser = await timer('browser launch', () => chromium.launch({...config.browser.launchOptions,timeout:30000}));
    for (const [name,width,height] of [['desktop',1280,800],['mobile',390,844]]) {
      const page = await timer(`${name} page creation`, () => browser.newPage({viewport:{width,height},deviceScaleFactor:1}));
      page.setDefaultTimeout(30000);
      const defects = [];
      page.on('pageerror', error => defects.push(`Uncaught page error: ${error.message}`));
      page.on('response', response => {
        if (response.status() >= 400 && new URL(response.url()).origin === new URL(url).origin) defects.push(`HTTP ${response.status()} for ${response.url()}`);
      });
      let response;
      try { response = await timer(`${name} navigation`, () => page.goto(url,{waitUntil:'load',timeout:45000})); }
      catch (error) {
        await page.close().catch(()=>{});
        console.error(error);
        fail('Navigation/browser infrastructure failed temporarily.',75);
      }
      if (!response || !response.ok()) {
        const status = response?.status();
        await page.close().catch(()=>{});
        fail(`Preview returned HTTP ${status ?? 'no response'}.`,!status || [408,429,500,502,503,504].includes(status) ? 75 : 1);
      }
      try {
        await timer(`${name} rendered-content wait`, async () => {
          await page.locator('body').waitFor({state:'visible'});
          await page.locator('h1').filter({hasText:'AETHERVALE'}).waitFor({state:'visible'});
          await page.waitForFunction(() => {
            const canvas = document.querySelector('canvas');
            if (!canvas || canvas.width < 2 || canvas.height < 2) return false;
            const pixel = canvas.getContext('2d')?.getImageData(Math.floor(canvas.width/2),Math.floor(canvas.height/2),1,1).data;
            return !!pixel && pixel[3] > 0;
          });
          await page.evaluate(() => document.fonts.ready);
          await page.waitForTimeout(500);
        });
        if (defects.length) fail(`Rendering defects: ${defects.join('; ')}`);
        await timer(`${name} screenshot`, () => page.screenshot({path:path.join(output,`final-${name}.png`),timeout:30000}));
      } catch (error) {
        await page.close().catch(()=>{});
        throw error;
      }
      await timer(`${name} page close`, () => page.close());
      console.log(`Saved ${path.join(output,`final-${name}.png`)}`);
    }
  } catch (error) {
    console.error(error);
    process.exitCode = error.exitCode || (browser && !browser.isConnected() ? 75 : 1);
  } finally {
    if (browser) {
      try { await timer('owned browser close', () => browser.close()); }
      catch (error) { console.error(error); process.exitCode ||= 75; }
    }
  }
})();
NODE
