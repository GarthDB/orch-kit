#!/usr/bin/env node
// Log and summarize Copilot CLI AI credits per slice/PR, and per session through account-figure marks.
//   copilot -p ... --max-ai-credits 400 --usage-output-file /tmp/u.json
//   node credits.mjs add <pr|slice> <role> /tmp/u.json   # role: author|reviewer-claude|reviewer-neon|...
//   node credits.mjs report                              # totals per pr/slice and per role
//   node credits.mjs mark start|stop <label> [--used N]  # session delta from the account figure (opencode, paseo, ...)
//   node credits.mjs calibrate                           # logged credits vs account change, to check the units match
// credits.csv columns: date,time,key,role,credits,status,models
// marks.csv columns:   date,time,event,label,used   (`mark` runs triggers/usage-report.sh unless --used is given; that costs a few credits)
import { readFileSync, appendFileSync, existsSync } from "node:fs";
import { execFileSync } from "node:child_process";
import { fileURLToPath } from "node:url";
const at = (p) => fileURLToPath(new URL(p, import.meta.url));
const csv = at("credits.csv");
const marks = at("marks.csv");
const usageCsv = at("usage.csv");
const now = () => {
  const d = new Date();
  const p = (n) => String(n).padStart(2, "0");
  return [
    `${d.getFullYear()}-${p(d.getMonth() + 1)}-${p(d.getDate())}`,
    `${p(d.getHours())}:${p(d.getMinutes())}`,
  ];
};
const [cmd, ...a] = process.argv.slice(2);

if (cmd === "add") {
  const [key, role, file] = a;
  const u = JSON.parse(readFileSync(file, "utf8"));
  if (!existsSync(csv))
    appendFileSync(csv, "date,time,key,role,credits,status,models\n");
  const credits = (u.totalNanoAiu / 1e9).toFixed(2);
  const models = Object.entries(u.modelMetrics ?? {})
    .map(([m, v]) => `${m}:${(v.totalNanoAiu / 1e9).toFixed(1)}`)
    .join(" ");
  const [date, time] = now();
  appendFileSync(
    csv,
    `${date},${time},${key},${role},${credits},${u.aiCreditsStatus},${models}\n`,
  );
  console.log(
    `${key} ${role}: ${credits} credits ($${(credits / 100).toFixed(2)})`,
  );
} else if (cmd === "report") {
  if (!existsSync(csv)) {
    console.log("credits.csv is empty: log a run with `add` first");
    process.exit(0);
  }
  const rows = readFileSync(csv, "utf8")
    .trim()
    .split("\n")
    .slice(1)
    .map((l) => l.split(","));
  for (const [title, idx] of [
    ["by key", 2],
    ["by role", 3],
  ]) {
    const t = {};
    for (const r of rows) t[r[idx]] = (t[r[idx]] ?? 0) + Number(r[4]);
    console.log(`\n${title}`);
    for (const [k, v] of Object.entries(t).sort((x, y) => y[1] - x[1]))
      console.log(
        `  ${k.padEnd(28)} ${v.toFixed(1).padStart(9)} credits  $${(v / 100).toFixed(2)}`,
      );
  }
} else if (cmd === "mark") {
  const [event, label] = a;
  if (!["start", "stop"].includes(event) || !label) {
    console.log("usage: credits.mjs mark start|stop <label> [--used N]");
    process.exit(1);
  }
  const i = a.indexOf("--used");
  if (i < 0) execFileSync(at("triggers/usage-report.sh"), { stdio: "inherit" });
  const used =
    i > -1
      ? a[i + 1]
      : readFileSync(usageCsv, "utf8").trim().split("\n").at(-1).split(",")[2];
  if (!existsSync(marks)) appendFileSync(marks, "date,time,event,label,used\n");
  const [date, time] = now();
  appendFileSync(marks, `${date},${time},${event},${label},${used}\n`);
  if (event === "stop") {
    const rows = readFileSync(marks, "utf8")
      .trim()
      .split("\n")
      .slice(1)
      .map((l) => l.split(","));
    const start = rows.filter((r) => r[2] === "start" && r[3] === label).at(-1);
    console.log(
      start
        ? `${label}: ${Number(used) - Number(start[4])} credits since ${start[0]} ${start[1]}`
        : `${label}: no start mark found`,
    );
  } else console.log(`${label}: started at ${used} used`);
} else if (cmd === "calibrate") {
  if (!existsSync(csv)) {
    console.log("credits.csv is empty: log a run with `add` first");
    process.exit(0);
  }
  const rows = readFileSync(csv, "utf8")
    .trim()
    .split("\n")
    .slice(1)
    .map((l) => l.split(","));
  const logged = rows.reduce((s, r) => s + Number(r[4]), 0);
  const u = readFileSync(usageCsv, "utf8")
    .trim()
    .split("\n")
    .slice(1)
    .map((l) => l.split(","));
  const from = rows[0]?.[0];
  const base = u.find((r) => r[0] >= from);
  const delta = u.at(-1)[2] - (base?.[2] ?? 0);
  console.log(
    `logged ${logged.toFixed(1)} credits since ${from}; account change ${delta}; logged/account ${(logged / delta).toFixed(2)}`,
  );
  console.log(
    "A ratio near or below 1 is expected (unlogged sessions). A ratio far above 1 means the units differ.",
  );
} else
  console.log(
    "usage: credits.mjs add <key> <role> <usage.json> | report | mark start|stop <label> | calibrate",
  );
