// capture-preview.mjs - screenshot the study tracker so a human can look at it.
//
// Rendered, not drawn: this is the same Edge render the gates measure, so what
// the screenshot shows is what the checks saw.

import { createRequire } from 'node:module';
import fs from 'node:fs';
const require = createRequire(import.meta.url);
const { chromium } = require('playwright');

const url = process.argv[2];
const outDir = process.argv[3];
fs.mkdirSync(outDir, { recursive: true });

const shots = [
  { name: 'phone-375', w: 375, h: 812 },
  { name: 'phone-360', w: 360, h: 780 },
  { name: 'desktop-1280', w: 1280, h: 900 },
];

const browser = await chromium.launch({ channel: 'msedge' });
for (const s of shots) {
  const ctx = await browser.newContext({
    viewport: { width: s.w, height: s.h },
    deviceScaleFactor: 2,
  });
  const page = await ctx.newPage();
  await page.goto(url, { waitUntil: 'load' });
  await page.waitForTimeout(250);
  const file = `${outDir}/${s.name}.png`;
  await page.screenshot({ path: file, fullPage: true });
  const kb = Math.round(fs.statSync(file).size / 1024);
  console.log(`${file}  ${s.w}x${s.h}  ${kb} KB`);
  await ctx.close();
}
await browser.close();