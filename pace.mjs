#!/usr/bin/env node
// AI credit pacing from usage.csv (date,time,used,cap). Plain node, no AI runs.
// Break days also come from breaks.txt (one a..b range or single date per line, # comments).
// --oneline prints a single status line for the daily report.
//   node pace.mjs [--month 2027-01] [--breaks 2027-01-01..2027-01-02,2027-01-10] [--reserve 5] [--cap 400000] [--days]
// Weekends count as working days. A break day has zero allowance. Used resets to 0 on the 1st.
import { readFileSync } from "node:fs";
import { fileURLToPath } from "node:url";

const arg = (name, def) => {
  const i = process.argv.indexOf(`--${name}`);
  return i > -1 ? process.argv[i + 1] : def;
};
const today = new Date().toISOString().slice(0, 10);
const month = arg("month", today.slice(0, 7));
const reserve = Number(arg("reserve", 5)) / 100;
const csv = fileURLToPath(new URL("usage.csv", import.meta.url));

const day = (s) =>
  Date.UTC(+s.slice(0, 4), +s.slice(5, 7) - 1, +s.slice(8, 10)) / 864e5;
const iso = (n) => new Date(n * 864e5).toISOString().slice(0, 10);

const rows = readFileSync(csv, "utf8")
  .trim()
  .split("\n")
  .slice(1)
  .map((l) => l.split(","))
  .filter((r) => r[0].startsWith(month) && r[2]);
if (!rows.length) {
  console.log(`No readings for ${month}`);
  process.exit(0);
}

const cap = Number(arg("cap", rows.at(-1)[3]));
const target = cap * (1 - reserve);
const first = day(`${month}-01`);
const last =
  day(`${month}-01`) +
  (new Date(Date.UTC(+month.slice(0, 4), +month.slice(5, 7), 0)).getUTCDate() -
    1);
const breaks = new Set();
let fileBreaks = "";
try {
  fileBreaks = readFileSync(fileURLToPath(new URL("breaks.txt", import.meta.url)), "utf8")
    .split("\n")
    .map((l) => l.replace(/#.*/, "").trim())
    .filter(Boolean)
    .join(",");
} catch {}
for (const b of [arg("breaks", ""), fileBreaks].join(",").split(",").filter(Boolean)) {
  const [a, z] = b.split("..");
  for (let d = day(a); d <= day(z ?? a); d++) breaks.add(d);
}
const working = (from, to) => {
  let n = 0;
  for (let d = from; d <= to; d++) if (!breaks.has(d)) n++;
  return n;
};

// end-of-day used = last reading of that day
const end = new Map();
for (const r of rows) end.set(day(r[0]), Number(r[2]));
const readDays = [...end.keys()].sort((a, b) => a - b);

const table = [];
let prevUsed = 0;
let prevDay = first - 1;
let over2x = 0;
for (const d of readDays) {
  const used = end.get(d);
  const startUsed = prevUsed;
  const left = working(d, last);
  const allowance =
    breaks.has(d) || left === 0 ? 0 : (target - startUsed) / left;
  const spent = used - startUsed;
  const span = d - prevDay;
  const ratio = allowance > 0 ? spent / (allowance * span) : NaN;
  if (ratio > 2) over2x++;
  table.push({ date: iso(d), spent, span, allowance, ratio, used });
  prevUsed = used;
  prevDay = d;
}

if (process.argv.includes("--days")) {
  console.log("date        spent  days  allowance  x pace   used");
  for (const t of table) {
    console.log(
      `${t.date}  ${String(Math.round(t.spent)).padStart(6)}  ${String(t.span).padStart(4)}  ${String(Math.round(t.allowance)).padStart(9)}  ${Number.isNaN(t.ratio) ? "   n/a" : t.ratio.toFixed(2).padStart(6)}  ${String(t.used).padStart(7)}`,
    );
  }
  console.log("");
}

if (process.argv.includes("--unattributed")) {
  const read = (f) => {
    try {
      return readFileSync(fileURLToPath(new URL(f, import.meta.url)), "utf8")
        .trim()
        .split("\n")
        .slice(1)
        .map((l) => l.split(","));
    } catch {
      return [];
    }
  };
  const adds = read("credits.csv").map((r) => ({
    at: `${r[0]} ${r[1]}`,
    date: r[0],
    credits: Number(r[4]),
  }));
  const windows = [];
  for (const m of read("marks.csv").filter((r) => r[2] === "stop")) {
    const start = read("marks.csv")
      .filter(
        (r) =>
          r[2] === "start" &&
          r[3] === m[3] &&
          `${r[0]} ${r[1]}` <= `${m[0]} ${m[1]}`,
      )
      .at(-1);
    if (start)
      windows.push({
        from: `${start[0]} ${start[1]}`,
        to: `${m[0]} ${m[1]}`,
        date: m[0],
        credits: Number(m[4]) - Number(start[4]),
      });
  }
  const outside = adds.filter(
    (x) => !windows.some((w) => x.at >= w.from && x.at <= w.to),
  );
  console.log("date        account  logged  marked  unattributed  share");
  let tot = [0, 0, 0];
  let before = first - 1;
  for (const t of table) {
    const inSpan = (e) => day(e.date) > before && day(e.date) <= day(t.date);
    const logged = outside.filter(inSpan).reduce((s, x) => s + x.credits, 0);
    const marked = windows.filter(inSpan).reduce((s, x) => s + x.credits, 0);
    const un = t.spent - logged - marked;
    tot = [tot[0] + t.spent, tot[1] + logged + marked, tot[2] + un];
    console.log(
      `${t.date}  ${String(Math.round(t.spent)).padStart(7)}  ${String(Math.round(logged)).padStart(6)}  ${String(Math.round(marked)).padStart(6)}  ${String(Math.round(un)).padStart(12)}  ${t.spent ? ((un / t.spent) * 100).toFixed(0).padStart(4) + "%" : "  n/a"}`,
    );
    before = day(t.date);
  }
  console.log(
    `total       ${String(Math.round(tot[0])).padStart(7)}  attributed ${Math.round(tot[1])}  unattributed ${Math.round(tot[2])} (${tot[0] ? ((tot[2] / tot[0]) * 100).toFixed(0) : 0}%)\n`,
  );
}

const lastDay = readDays.at(-1);
const used = end.get(lastDay);
const remainingDays = working(lastDay + 1, last);
const elapsedWorking = working(first, lastDay);
const totalWorking = working(first, last);
const linear = target * (elapsedWorking / totalWorking);
const pacePct = (used / linear) * 100;
const allowanceNext = remainingDays ? (target - used) / remainingDays : 0;

const window = readDays.filter((d) => d > lastDay - 7);
const base = window.length > 1 ? end.get(window[0]) : 0;
const spanDays =
  window.length > 1 ? window.at(-1) - window[0] : lastDay - first + 1;
const burn = (used - base) / Math.max(1, spanDays);
const runOut =
  burn > 0 ? iso(lastDay + Math.floor((cap - used) / burn)) : "never";
const projected = used + burn * remainingDays;

const level = pacePct >= 130 ? "RED" : pacePct >= 110 ? "AMBER" : "green";
const dev = Math.abs(projected / target - 1);
let grade = dev <= 0.05 ? "A" : dev <= 0.1 ? "B" : dev <= 0.2 ? "C" : "D";
if (projected > cap) grade = "D";
if (grade === "A" && over2x) grade = "B";

const k = (n) => `${(n / 1000).toFixed(1)}K`;
if (process.argv.includes("--oneline")) {
  console.log(
    `pace ${month}: ${pacePct.toFixed(0)}% of linear (${level}), allowance ${k(allowanceNext)}/day over ${remainingDays} days, runs out ${runOut}, grade ${grade}${lastDay < last ? " (projected)" : ""}`,
  );
  process.exit(0);
}
console.log(
  `${month}  as of ${iso(lastDay)}: ${k(used)} / ${k(cap)} (target ${k(target)} with ${reserve * 100}% reserve)`,
);
console.log(
  `pace: ${pacePct.toFixed(0)}% of linear (${level}); next-day allowance ${k(allowanceNext)} over ${remainingDays} working days left`,
);
console.log(
  `burn (7-day): ${k(burn)}/day; runs out ${runOut}; projected month end ${k(projected)}`,
);
console.log(
  `grade${lastDay < last ? " (projected)" : ""}: ${grade}${over2x ? `  (${over2x} day(s) above 2x allowance)` : ""}`,
);
