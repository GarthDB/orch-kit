import { createRequire } from 'node:module';
const { chromium } = createRequire(import.meta.url)('/Users/garthdb/.paseo/worktrees/059m7b51/feat-report-figma-section/node_modules/.pnpm/playwright-core@1.64.1/node_modules/playwright-core');
const b = await chromium.launch({ executablePath: '/Applications/Google Chrome.app/Contents/MacOS/Google Chrome', headless: true });
const out = process.env.HOME + '/orch-kit/reports/2460-screens/';
for (const k of ['D']) for (const w of [390,1100]) {
  const p = await b.newPage({ viewport: { width: w, height: 900 } });
  await p.goto('file:///Users/garthdb/orch-kit/r2w.eiIL/page-'+k+'.html');
  const m = await p.evaluate(() => {
    const h = [...document.querySelectorAll('h2')].find(x => x.textContent === 'Figma alignment');
    h.scrollIntoView();
    const reg = document.querySelector('[aria-label="Figma alignment"]');
    const th = [...reg.querySelectorAll('thead th')].map(t => { const r=t.getBoundingClientRect(); return [t.textContent, Math.round(r.left), Math.round(r.right)]; });
    const rr = reg.getBoundingClientRect();
    const cards = reg.querySelector('table').getAttribute('class');
    return { docW: document.documentElement.scrollWidth, vw: innerWidth, regL: Math.round(rr.left), regR: Math.round(rr.right), th: th.slice(0,3), tableClass: cards, vis: getComputedStyle(reg.querySelector('thead')).display };
  });
  console.log(k, w, JSON.stringify(m));
  await p.screenshot({ path: out + 'r2-' + k + '-' + w + '.png' });
  await p.close();
}
await b.close();
