#!/usr/bin/env node
// extract-questions.mjs: turn the ```json questions block from an author's or
// reviewer's final message into ask payloads, one per question.
//
//   node extract-questions.mjs [--pr N] [--agent ID] [--priority P2] < final-message.txt
//
// Reads the message on stdin. If several questions blocks are present, uses the
// last one, since round N repeats any open questions. Prints a JSON array of asks
// to stdout; problems go to stderr. Exit codes: 0 ok (array may be empty),
// 1 block missing or invalid, 2 usage.
//
// Each item is a valid ask_create input for GarthDB/paseo-asks (local/stock-paseo): one
// per question, recommended action first, Blocks / If unanswered / Evidence in the body.
// A decision needs >= 2 resolve actions; anything else becomes a followup with a send
// action. File them with: ... | node asks-cli.mjs create-many

import { readFileSync } from "node:fs";

const args = process.argv.slice(2);
const opt = (name, dflt) => {
  const i = args.indexOf(name);
  return i >= 0 && args[i + 1] ? args[i + 1] : dflt;
};
if (args.includes("-h") || args.includes("--help")) {
  console.error(readFileSync(new URL(import.meta.url)).toString().split("\n").slice(1, 15).join("\n"));
  process.exit(2);
}
const pr = opt("--pr", "");
const agent = opt("--agent", "");
const priority = opt("--priority", "P2");

const text = readFileSync(0, "utf8");
const blocks = [...text.matchAll(/```json[ \t]+questions[ \t]*\r?\n([\s\S]*?)```/g)];
if (blocks.length === 0) {
  console.error("extract-questions: no ```json questions block found");
  process.exit(1);
}

let items;
try {
  items = JSON.parse(blocks.at(-1)[1]);
} catch (e) {
  console.error(`extract-questions: block is not valid JSON: ${e.message}`);
  process.exit(1);
}
if (!Array.isArray(items)) {
  console.error("extract-questions: block must be a JSON array");
  process.exit(1);
}

// Accept the shapes workers actually produce:
//   q | question | title
//   options: ["a: text", ...] | [{key?, label, prompt?}, ...] | {a: "text", ...}
function normalizeOptions(raw) {
  if (Array.isArray(raw)) {
    return raw.map((o, i) => {
      if (typeof o === "string") return o;
      if (o && typeof o === "object") {
        const k = o.key ?? o.id ?? String.fromCharCode(97 + i);
        const label = o.label ?? o.text ?? o.title ?? "";
        return label.match(/^\s*\w+\s*:/) ? label : `${k}: ${label}`;
      }
      return String(o);
    });
  }
  if (raw && typeof raw === "object") return Object.entries(raw).map(([k, v]) => `${k}: ${v}`);
  return [];
}

const problems = [];
const source = [pr && `PR #${pr}`, agent && `agent ${agent}`].filter(Boolean).join(", ");
const asks = items.map((it, n) => {
  const where = `question ${n + 1}`;
  const q = it?.q ?? it?.question ?? it?.title;
  if (typeof q !== "string" || !q.trim()) problems.push(`${where}: missing q`);
  const options = normalizeOptions(it?.options);
  if (options.length < 2 || options.length > 4) problems.push(`${where}: needs 2 to 4 options, has ${options.length}`);
  const key = (o) => o.split(":")[0].trim();
  const keys = options.map(key);
  if (it?.recommend && !keys.includes(String(it.recommend))) problems.push(`${where}: recommend '${it.recommend}' is not an option key`);
  if (it?.if_unanswered && !keys.includes(String(it.if_unanswered))) problems.push(`${where}: if_unanswered '${it.if_unanswered}' is not an option key`);
  const kind = ["decision", "followup", "source-conflict"].includes(it?.kind) ? it.kind : "decision";
  const blocksList = Array.isArray(it?.blocks) ? it.blocks.filter((b) => b && b !== "none") : [];

  const body = [
    q,
    "",
    ...options.map((o) => `- ${o}${key(o) === String(it?.recommend) ? "  (recommended)" : ""}`),
    "",
    `Blocks: ${blocksList.length ? blocksList.join(", ") : "nothing"}`,
    `If unanswered: ${it?.if_unanswered ?? it?.recommend ?? "recommended option"}`,
    `Evidence: ${it?.evidence ?? "none given"}`,
    source && `Source: ${source}`,
  ].filter((l) => l !== undefined && l !== "").join("\n");

  // Output matches the Asks plugin's ask_create input exactly, so it can go straight to
  // `asks-cli.mjs create-many`. A resolve click reports back "<id> (<title>) resolved: <label>",
  // so each label carries the option key; the full option text is in the body.
  const askKind = kind === "decision" && options.length >= 2 ? "decision" : "followup";
  const label = (o) => (o.length <= 60 ? o : o.slice(0, 57) + "...");
  return {
    kind: askKind,
    title: `[${priority}] ${String(q ?? "").trim()}`.slice(0, 200),
    body: kind === "source-conflict" ? `${body}\n\nSource conflict: the orchestrator files one gap bead.` : body,
    priority: Number(priority.replace(/\D/g, "")) || 2,
    ...(blocksList.length ? { blocks: blocksList.map((b) => String(b).slice(0, 100)).slice(0, 20) } : {}),
    actions:
      askKind === "decision"
        ? options
            .map((o) => ({ label: label(o), kind: "resolve", recommended: key(o) === String(it?.recommend) }))
            .sort((x, y) => Number(y.recommended) - Number(x.recommended))
        : kind === "source-conflict"
          ? [{ label: "File the gap bead", kind: "send", prompt: `File one source-conflict gap bead for: ${String(q ?? "").trim()}` }]
          : [], // the human answers with Reply (free text), which reaches the owner as an [asks] message
  };
});

for (const p of problems) console.error(`extract-questions: ${p}`);
console.log(JSON.stringify(asks, null, 2));
process.exit(problems.length ? 1 : 0);
