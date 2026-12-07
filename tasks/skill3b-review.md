Goal: review PR 2391 (skill PR 3b): SKILL.md needs-MCP rows now use `npx -y @adobe/design-data-mcp@1.20.0 call`, sync-mcp-pin.mjs guard, patch changeset for @adobe/design-data-skill.
Bead: spectrum-design-data-9fe.6.1.
Focus: (1) diff touches only tools/design-data-skill and one changeset; no mcp or snapshot-file edits; (2) every needs-MCP row maps to a real mcp tool name that `call`/`list` supports in 1.20.0 (run `npx -y @adobe/design-data-mcp@1.20.0 list` and one `call`); (3) the guard in sync-mcp-pin.mjs fails when a row loses the pin (mutate it: swap a pin in a scratch copy, show it fails; the author added no test, say if one is warranted); (4) changeset linter passes; (5) PR body claims match command output on the head.
Required checks: gh pr checks 2391, pr-gate, changeset linter.
