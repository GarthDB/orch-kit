STATUS: ready
HOST: local
VARIANT: data
CONFLICT: none (tools/design-data-agent-mcp only)

# MCP query/suggest: show the resolved value of alias tokens

Goal: query and suggest output show each token's final value (default modes), plus the full alias chain in the full view, so agents stop chaining `query uuid=` calls.
Bead: spectrum-design-data-94pk.2 (epic 94pk; 21 of 36 harness runs chained uuid lookups)
In scope: tools/design-data-agent-mcp/src/tools/read.js (and data.js if the output is shaped there): resolve alias values via the existing CLI/core resolve path, do not reimplement alias walking; compact view adds the final value, full view adds the chain; update README/llms.txt/SKILL.md lines that describe the output; ava tests; changeset for @adobe/design-data-agent-mcp.
Out of scope: relationship part/context in component queries (94pk.3), empty-result near matches (94pk.4), CLI compact default (94pk.7), harness rerun (94pk.5), any sdk/ change.
Constraints: output must stay smaller than today per token on average (this epic cuts size): value only in compact view. No sdk change: if the CLI cannot return resolved values, STOP and report the missing flag.
Precedent: look at git log for tools/design-data-agent-mcp (recent PRs touching read.js) and copy the test and changeset layout from the newest one.
Stop if: the example from the bead (container-padding-small -> spacing-200 = 12px) already prints 12px on origin/main.
