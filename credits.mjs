#!/usr/bin/env node
// Log and summarize Copilot CLI AI credits per slice/PR.
//   copilot -p ... --max-ai-credits 400 --usage-output-file /tmp/u.json
//   node credits.mjs add <pr|slice> <role> /tmp/u.json   # role: author|reviewer-claude|reviewer-neon|...
//   node credits.mjs report                              # totals per pr/slice and per role
import { readFileSync, appendFileSync, existsSync } from 'node:fs';
import { fileURLToPath } from 'node:url';
const csv = fileURLToPath(new URL('credits.csv', import.meta.url));
const [cmd, ...a] = process.argv.slice(2);
if (cmd === 'add') {
  const [key, role, file] = a;
  const u = JSON.parse(readFileSync(file, 'utf8'));
  if (!existsSync(csv)) appendFileSync(csv, 'date,key,role,credits,status,models\n');
  const credits = (u.totalNanoAiu / 1e9).toFixed(2);
  const models = Object.entries(u.modelMetrics ?? {}).map(([m, v]) => `${m}:${(v.totalNanoAiu / 1e9).toFixed(1)}`).join(' ');
  appendFileSync(csv, `${new Date().toISOString().slice(0, 10)},${key},${role},${credits},${u.aiCreditsStatus},${models}\n`);
  console.log(`${key} ${role}: ${credits} credits ($${(credits / 100).toFixed(2)})`);
} else if (cmd === 'report') {
  const rows = readFileSync(csv, 'utf8').trim().split('\n').slice(1).map((l) => l.split(','));
  for (const [title, idx] of [['by key', 1], ['by role', 2]]) {
    const t = {};
    for (const r of rows) t[r[idx]] = (t[r[idx]] ?? 0) + Number(r[3]);
    console.log(`\n${title}`);
    for (const [k, v] of Object.entries(t).sort((x, y) => y[1] - x[1])) console.log(`  ${k.padEnd(28)} ${v.toFixed(1).padStart(9)} credits  $${(v / 100).toFixed(2)}`);
  }
} else console.log('usage: credits.mjs add <key> <role> <usage.json> | report');
