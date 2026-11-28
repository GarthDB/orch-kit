#!/usr/bin/env node
// asks-cli.mjs: call the Asks plugin from a shell, as the calling agent, without its MCP tools.
//
// The asks MCP tools are a stdio bridge that POSTs to the plugin's localhost listener.
// This makes the same call, so an agent whose session lost the asks tools (the fork
// attaches them only at session open) can still create, update, list and resolve asks.
// Answers still come back to that agent as [asks] messages.
//
//   asks-cli.mjs ask_list   '{"status":"active","scope":"mine"}'
//   asks-cli.mjs ask_create '{"kind":"decision","title":"...","actions":[...]}'
//   asks-cli.mjs ask_create - < ask.json
//   asks-cli.mjs create-many < asks.json        # JSON array, e.g. from extract-questions.mjs
//   asks-cli.mjs ask_resolve '{"id":"A812"}'
//
// Caller: $PASEO_AGENT_ID (set in every Paseo agent's shell), or --agent <full id>.
// Listener: $PASEO_ASKS_DIR, else $PASEO_HOME/plugin-data/asks, else ~/.paseo/plugin-data/asks.
// Runs only on the host where the Asks plugin runs (the MacBook). Exit 1 on a tool error.

import { readFileSync } from "node:fs";
import { homedir } from "node:os";
import { join } from "node:path";

const argv = process.argv.slice(2);
const agentFlag = argv.indexOf("--agent");
const agentId = agentFlag >= 0 ? argv.splice(agentFlag, 2)[1] : process.env.PASEO_AGENT_ID;
const [tool, raw] = argv;

if (!tool || tool === "-h" || tool === "--help") {
  console.error(readFileSync(new URL(import.meta.url)).toString().split("\n").slice(1, 18).join("\n"));
  process.exit(2);
}
if (!agentId) {
  console.error("asks-cli: no caller: set PASEO_AGENT_ID or pass --agent <full agent id>");
  process.exit(2);
}

const dir = process.env.PASEO_ASKS_DIR ?? join(process.env.PASEO_HOME ?? join(homedir(), ".paseo"), "plugin-data", "asks");
let listener;
try {
  listener = JSON.parse(readFileSync(join(dir, "server.json"), "utf8"));
} catch {
  console.error(`asks-cli: no ${join(dir, "server.json")}: is the Asks plugin running on this host?`);
  process.exit(2);
}

async function call(name, args) {
  const res = await fetch(`http://127.0.0.1:${listener.port}/call`, {
    method: "POST",
    headers: { "content-type": "application/json", authorization: `Bearer ${listener.token}` },
    body: JSON.stringify({ agentId, cwd: process.cwd(), name, arguments: args }),
  });
  const json = await res.json().catch(() => ({}));
  if (!res.ok) throw new Error(json.error ?? `${res.status} ${res.statusText} (plugin restarted? re-run)`);
  return json; // { text, isError }
}

const readInput = (value) => {
  if (value === undefined) return {};
  const text = value === "-" ? readFileSync(0, "utf8") : value;
  return JSON.parse(text);
};

try {
  if (tool === "create-many") {
    const asks = readInput(raw ?? "-");
    if (!Array.isArray(asks)) throw new Error("create-many reads a JSON array");
    let failed = 0;
    for (const ask of asks) {
      const r = await call("ask_create", ask);
      if (r.isError) failed++;
      console.log(r.isError ? `ERROR ${ask.title}: ${r.text}` : r.text);
    }
    process.exit(failed ? 1 : 0);
  }
  const r = await call(tool, readInput(raw));
  console.log(r.text);
  process.exit(r.isError ? 1 : 0);
} catch (error) {
  console.error(`asks-cli: ${error.message}`);
  process.exit(1);
}
