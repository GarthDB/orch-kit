import { writeFileSync, readFileSync } from 'node:fs';
import { renderPage } from '/Users/garthdb/.paseo/worktrees/059m7b51/feat-report-figma-section/docs/site/config/platform-alignment.js';
import { validateHistoryText } from '/Users/garthdb/.paseo/worktrees/059m7b51/feat-report-figma-section/tools/platform-usage/lib/validate-history.mjs';
const L = readFileSync('h.jsonl','utf8').trim().split('\n').map(l=>JSON.parse(l));
const [old, fig] = L;
const shell = (b)=>'<!doctype html><meta name=viewport content="width=device-width,initial-scale=1"><body style="margin:0;padding:8px;font-family:sans-serif">'+b+'</body>';
const clone = (o,d,fx)=>{const c=JSON.parse(JSON.stringify(o));c.snapshot=d;if(fx)fx(c);return c;};
// A: old + fig; B: old+fig+newer without figma; C: old only; D: hostile
const newer = clone(old,'2026-12-07'); newer.asOf = {...newer.asOf, repoSha:'abc'};
const hostile = clone(fig,'2026-12-08',c=>{ for (const k of ['constructor','__proto__','toString','hasOwnProperty']) Object.defineProperty(c.figma,k,{value:{...c.figma.web,fileName:'<img src=x onerror=alert(1)>|\n'+k,share:50},enumerable:true,configurable:true,writable:true}); });
const out = {A:[old,fig],B:[old,fig,newer],C:[old],D:[old,fig,hostile]};
for (const [k,v] of Object.entries(out)) { writeFileSync('page-'+k+'.html', shell(renderPage(v))); console.log(k, 'validate', JSON.stringify(validateHistoryText(v.map(x=>JSON.stringify(x)).join('\n')).slice(0,2))); }
