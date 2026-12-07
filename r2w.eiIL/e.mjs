import { readFileSync } from 'node:fs';
import { renderPage } from '/Users/garthdb/.paseo/worktrees/059m7b51/feat-report-figma-section/docs/site/config/platform-alignment.js';
const L = readFileSync('h.jsonl','utf8').trim().split('\n').map(l=>JSON.parse(l));
const cl=(f)=>{const c=JSON.parse(JSON.stringify(L[1]));f(c);return c;};
const cells=(h)=>{const i=h.indexOf("<h2>Figma alignment"); const s=h.slice(i); return [...s.matchAll(/<tr><th scope="row">(iOS|Web|Android)<\/th><td>(.*?)<\/td>/g)].map(m=>m[1]+":"+m[2].replace(/<[^>]*>/g,"")).slice(0,3)};
const cases={nan:c=>{c.figma.web.matched=NaN;c.figma.web.compared=Infinity;c.figma.web.share=NaN},zero:c=>{c.figma.web.compared=0;c.figma.web.matched=0;c.figma.web.share=0},empty:c=>{c.figma={}},str:c=>{c.figma.web.share='<b>'}};
for(const [k,f] of Object.entries(cases)){const h=renderPage([L[0],cl(f)]);console.log(k,JSON.stringify(cells(h)),/NaN|Infinity|∞/.test(h)?'LEAK':'', h.includes('<b>')?'RAW':'', /no snapshot records Figma/.test(h)?'n/a-note':'');}
