import {execSync} from 'child_process';import fs from 'fs';
const files=fs.readFileSync(process.argv[2],'utf8').trim().split('\n').filter(f=>f.endsWith('.json')&&!f.includes('.changeset'));
const sh=(c)=>execSync(c,{maxBuffer:1e9}).toString();
const V4=/^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{4}-[0-9a-f]{12}$/i.source;
let mism=0,n=0,bad=0,fmt=0;const added=[];
function strip(o,top){if(Array.isArray(o))return o.map(x=>strip(x));if(o&&typeof o==='object'){
 const r={};for(const[k,v]of Object.entries(o)){if(k==='uuid'){added.push(v);continue}
  if(k==='modes'&&Array.isArray(v)){r[k]=v.map(m=>m&&typeof m==='object'&&'name'in m&&'uuid'in m?(added.push(m.uuid),m.name):strip(m));continue}
  r[k]=strip(v)}return r}return o}
for(const f of files){let base;try{base=sh(`git show origin/main:${f}`)}catch{console.log('new',f);continue}
 const head=fs.readFileSync(f,'utf8');
 const s=strip(JSON.parse(head));
 if(JSON.stringify(s)!==JSON.stringify(JSON.parse(base))){mism++;console.log('MISMATCH',f)}
 // line-level: removing lines with uuid must give base (except modes)
 n++}
for(const u of added)if(!new RegExp(V4).test(u))bad++;
console.log({files:n,mism,added:added.length,uniq:new Set(added).size,badformat:bad});
fs.writeFileSync(process.argv[3],JSON.stringify(added));
