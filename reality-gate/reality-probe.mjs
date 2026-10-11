// reality-probe.mjs - measure what only a RENDERED page can tell you.
//
// The deterministic layers (conformance.ps1, reference-coverage.ps1) read source
// text. Three of the six findings in EXPERIENCE-REALITY.md existed ONLY here:
// a composited contrast failure, a primary signal invisible at phone width, and
// a content-stress harness masked by a structural overflow.
//
// Those need computed values, which `--screenshot` cannot produce. This probe
// drives the installed Edge through Playwright and reports measured numbers.
// It measures; it does not judge. verify-reality.ps1 owns the verdicts.
//
// Every value here is OBSERVED. Anything it cannot reach is reported as
// UNVERIFIED rather than omitted -- see "notMeasured" in the output.

import { createRequire } from 'node:module';
import fs from 'node:fs';
import path from 'node:path';

const require = createRequire(import.meta.url);
const { chromium } = require('playwright');

function arg(name, fallback) {
  const i = process.argv.indexOf(`--${name}`);
  return i !== -1 && process.argv[i + 1] ? process.argv[i + 1] : fallback;
}

const configPath = arg('config');
if (!configPath) {
  console.error('usage: node reality-probe.mjs --config <probe.config.json> [--out <file>]');
  process.exit(2);
}
// Windows PowerShell 5.1 writes a UTF-8 BOM with Set-Content, and JSON.parse
// rejects it. Strip it rather than trusting the caller to write clean bytes.
const rawCfg = fs.readFileSync(configPath, 'utf8').replace(/^\uFEFF/, '');
const cfg = JSON.parse(rawCfg);
const outFile = arg('out', null);

// ---------------------------------------------------------------------------
// Injected into the page. Walks the ancestor chain for an opaque background and
// alpha-composites translucent layers, because a contrast failure only exists
// once the layers are actually stacked.
// ---------------------------------------------------------------------------
const pageScript = (targets, vpName) => {
  function parseColor(str) {
    if (!str) return null;
    const m = String(str).match(/rgba?\(([^)]+)\)/);
    if (!m) return null;
    const p = m[1].split(',').map((x) => parseFloat(x.trim()));
    return { r: p[0], g: p[1], b: p[2], a: p.length > 3 ? p[3] : 1 };
  }
  function over(fg, bg) {
    const a = fg.a;
    return {
      r: fg.r * a + bg.r * (1 - a),
      g: fg.g * a + bg.g * (1 - a),
      b: fg.b * a + bg.b * (1 - a),
      a: 1,
    };
  }
  function effBg(el) {
    let stack = [];
    let e = el;
    while (e) {
      const c = parseColor(getComputedStyle(e).backgroundColor);
      if (c && c.a > 0) {
        stack.push(c);
        if (c.a >= 0.999) break;
      }
      e = e.parentElement;
    }
    let acc = { r: 255, g: 255, b: 255, a: 1 };
    for (let i = stack.length - 1; i >= 0; i--) acc = over(stack[i], acc);
    acc.stacked = stack.length;
    return acc;
  }
  function lum(c) {
    const f = (v) => {
      v /= 255;
      return v <= 0.03928 ? v / 12.92 : Math.pow((v + 0.055) / 1.055, 2.4);
    };
    return 0.2126 * f(c.r) + 0.7152 * f(c.g) + 0.0722 * f(c.b);
  }
  function ratio(a, b) {
    const l1 = lum(a);
    const l2 = lum(b);
    const hi = Math.max(l1, l2);
    const lo = Math.min(l1, l2);
    return (hi + 0.05) / (lo + 0.05);
  }
  function actuallyVisible(el) {
    const cs = getComputedStyle(el);
    if (cs.display === 'none' || cs.visibility === 'hidden') return false;
    return el.offsetParent !== null || cs.position === 'fixed';
  }

  const result = { contrast: [], breakpoint: [], notMeasured: [] };

  // A declared behaviour can differ per viewport (hidden on tablet, visible on
  // desktop). Resolve the expectation for THIS viewport before judging it.
  const expectFor = (t) =>
    t.expected !== undefined
      ? t.expected
      : t.expectedByViewport
        ? t.expectedByViewport[vpName]
        : undefined;

  for (const t of targets) {
    const expected = expectFor(t);
    let el = null;
    try {
      el = document.querySelector(t.selector);
    } catch (e) {
      result.notMeasured.push({ label: t.label, reason: `bad selector: ${t.selector}` });
      continue;
    }
if (!el) {
      // An absent element is a real fact, not a measurement failure. But it can
      // only VIOLATE a rule that was declared: with no expectation, absence is
      // simply absence and must not be reported as a failure.
      result.contrast.push({
        label: t.label,
        selector: t.selector,
        verdict: 'UNVERIFIED',
        reason: 'element not present at this viewport',
      });
      if (expected !== undefined) {
        result.breakpoint.push({
          label: t.label,
          selector: t.selector,
          expected,
          actual: 'absent',
          verdict: expected === 'absent' ? 'PASS' : 'FAIL',
        });
      }
      continue;
    }
    if (!actuallyVisible(el)) {
      result.contrast.push({
        label: t.label,
        selector: t.selector,
        verdict: 'NOT_APPLICABLE',
        reason: 'element is not rendered at this viewport',
      });
      if (expected) {
        result.breakpoint.push({
          label: t.label,
          selector: t.selector,
          expected,
          actual: 'hidden',
          verdict: expected === 'hidden' ? 'PASS' : 'FAIL',
        });
      }
      continue;
    }

    const cs = getComputedStyle(el);
    const fg = parseColor(cs.color);
    const bg = effBg(el);
    const fontPx = parseFloat(cs.fontSize);
    const weight = parseInt(cs.fontWeight, 10) || 400;
    const bold = weight >= 700;
    // WCAG 2.2 AA: large text is >=24px, or >=18.66px when bold.
    const large = fontPx >= 24 || (bold && fontPx >= 18.66);
    const required = large ? 3.0 : 4.5;

    // A background-image (gradient, photo, pattern) paints over the background
    // colour, so the composited pair is not knowable from computed style.
    // Reporting a ratio here would be inventing evidence, so this reports
    // UNVERIFIED with the reason instead.
    let imgNode = el;
    let bgImage = 'none';
    while (imgNode && bgImage === 'none') {
      bgImage = getComputedStyle(imgNode).backgroundImage;
      imgNode = imgNode.parentElement;
    }
    const painted = bgImage && bgImage !== 'none';

    if (painted) {
      result.contrast.push({
        label: t.label,
        selector: t.selector,
        fg: `rgb(${Math.round(fg.r)}, ${Math.round(fg.g)}, ${Math.round(fg.b)})`,
        verdict: 'UNVERIFIED',
        reason: 'background-image is present, so the painted colour behind this text cannot be derived from computed style',
        backgroundImage: bgImage.slice(0, 80),
      });
    } else {
      const r = ratio(fg, bg);
      result.contrast.push({
        label: t.label,
        selector: t.selector,
        fg: `rgb(${Math.round(fg.r)}, ${Math.round(fg.g)}, ${Math.round(fg.b)})`,
        bg: `rgb(${Math.round(bg.r)}, ${Math.round(bg.g)}, ${Math.round(bg.b)})`,
        stackedLayers: bg.stacked || null,
        fontPx: Number(fontPx.toFixed(2)),
        bold,
        large,
        ratio: Number(r.toFixed(3)),
        required,
        verdict: r >= required ? 'PASS' : 'FAIL',
      });
    }

    if (expected) {
      const actual = cs.display === 'none' ? 'hidden' : 'visible';
      result.breakpoint.push({
        label: t.label,
        selector: t.selector,
        expected,
        actual,
        verdict: actual === expected ? 'PASS' : 'FAIL',
      });
    }
  }
  return result;
};

(async () => {
  const browser = await chromium.launch({ channel: 'msedge' });
  const report = {
    fixture: cfg.fixture,
    url: cfg.url,
    probedAt: new Date().toISOString(),
    engine: 'msedge (installed channel, no browser download)',
    viewports: [],
    focus: [],
    consoleErrors: [],
    pageErrors: [],
    failedRequests: [],
    notMeasured: [],
  };

  for (const vp of cfg.viewports) {
    const ctx = await browser.newContext({
      viewport: { width: vp.w, height: vp.h },
      deviceScaleFactor: 1,
    });
    const page = await ctx.newPage();
    page.on('console', (m) => {
      if (m.type() === 'error') report.consoleErrors.push(`[${vp.name}] ${m.text()}`);
    });
    page.on('pageerror', (e) => report.pageErrors.push(`[${vp.name}] ${e.message}`));
    // A console error that says "404" without saying WHICH url is not actionable.
    // Recording the url turns a mystery into a fact.
    page.on('response', (r) => {
      if (r.status() >= 400) report.failedRequests.push(`[${vp.name}] HTTP ${r.status()} ${r.url()}`);
    });

    const resp = await page.goto(cfg.url, { waitUntil: 'load' });
    report.mainStatus = resp ? resp.status() : 0;
    report.mainUrl = cfg.url;
    await page.waitForTimeout(cfg.settleMs ?? 120);

    const measured = await page.evaluate((arg) => {
      const fn = eval(`(${arg.src})`);
      return fn(arg.targets, arg.vpName);
    }, { src: pageScript.toString(), targets: cfg.targets, vpName: vp.name });

    const geo = await page.evaluate(() => ({
      innerWidth: window.innerWidth,
      scrollWidth: document.documentElement.scrollWidth,
      scrollHeight: document.documentElement.scrollHeight,
    }));

    const overflowPx = geo.scrollWidth - geo.innerWidth;
    report.viewports.push({
      name: vp.name,
      width: vp.w,
      ...geo,
      overflowPx,
      hasHorizontalOverflow: overflowPx > 1,
      contrast: measured.contrast,
      breakpoint: measured.breakpoint,
      notMeasured: measured.notMeasured,
    });
    await ctx.close();
  }

  // Focus order and focus visibility, measured at the reference viewport only.
  if (cfg.focus && cfg.focus.tabs > 0) {
    const ctx = await browser.newContext({ viewport: { width: 1280, height: 800 } });
    const page = await ctx.newPage();
    await page.goto(cfg.url, { waitUntil: 'load' });
    await page.waitForTimeout(cfg.settleMs ?? 120);
    // A headless page does not hold focus on arrival, so the first Tab can be
    // swallowed by the browser. Make the document focusable and focus it, so
    // tab order measures the page's own order rather than a headless default.
    await page.evaluate(() => {
      document.body.setAttribute('tabindex', '-1');
      document.body.focus();
    });
    for (let i = 1; i <= cfg.focus.tabs; i++) {
      await page.keyboard.press('Tab');
      const info = await page.evaluate(() => {
        const el = document.activeElement;
        if (!el || el === document.body) return { target: 'body', visible: false };
        const cs = getComputedStyle(el);
        const outlineVisible =
          cs.outlineStyle !== 'none' && parseFloat(cs.outlineWidth) > 0;
        const shadowVisible = cs.boxShadow && cs.boxShadow !== 'none';
        let label = el.tagName.toLowerCase();
        if (el.id) label += `#${el.id}`;
        else if (el.className && typeof el.className === 'string')
          label += `.${el.className.trim().split(/\s+/).join('.')}`;
        return {
          target: label,
          outline: `${cs.outlineStyle} ${cs.outlineWidth}`,
          visible: outlineVisible || shadowVisible,
        };
      });
      report.focus.push({ tab: i, ...info });
    }
    await ctx.close();
  }

  if (cfg.domCounts && cfg.domCounts.length) {
    const ctx = await browser.newContext({ viewport: { width: 375, height: 812 } });
    const page = await ctx.newPage();
    await page.goto(cfg.url, { waitUntil: 'load' });
    await page.waitForTimeout(cfg.settleMs ?? 120);
    report.domCounts = await page.evaluate((sels) => {
      const out = {};
      for (const s of sels) {
        const els = document.querySelectorAll(s.selector);
        let h = 0;
        if (els[0]) { const r = els[0].getBoundingClientRect(); h = Math.round(r.height); }
        out[s.name] = { count: els.length, firstHeight: h };
      }
      return out;
    }, cfg.domCounts);
    await ctx.close();
  }

  // Honest limits of this probe, reported rather than implied.
  report.notMeasured.push(
    'focus visibility is a computed-style check; it does not prove the indicator is perceivable',
    'contrast is computed from the composited colour chain; images, gradients-as-background-image and canvas are not sampled',
    'no visual-regression baseline is compared, so "looks wrong" beyond these numbers is out of scope'
  );

  await browser.close();
  const json = JSON.stringify(report, null, 2);
  if (outFile) {
    fs.mkdirSync(path.dirname(outFile), { recursive: true });
    fs.writeFileSync(outFile, json);
    console.log(`probe written: ${outFile}`);
  } else {
    console.log(json);
  }
})().catch((e) => {
  console.error('PROBE ERROR:', e && e.message ? e.message : e);
  process.exit(1);
});