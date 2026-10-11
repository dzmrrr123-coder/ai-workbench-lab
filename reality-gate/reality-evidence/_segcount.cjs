const { chromium } = require('playwright');
(async () => {
  const b = await chromium.launch({ channel: 'msedge' });
  const p = await b.newPage({ viewport: { width: 375, height: 812 } });
  await p.goto('http://127.0.0.1:8793/track-belajar/index.html', { waitUntil: 'load' });
  const out = await p.evaluate(() => {
    const segs = document.querySelectorAll('.seg');
    const missed = document.querySelectorAll('.seg-missed');
    const after = document.querySelectorAll('.seg-after-break');
    const cs = segs[0] ? getComputedStyle(segs[0]) : null;
    return { segs: segs.length, missed: missed.length, after: after.length,
             threadH: document.querySelector('.thread') ? document.querySelector('.thread').getBoundingClientRect().height : 0 };
  });
  await b.close();
  console.log(JSON.stringify(out));
})();