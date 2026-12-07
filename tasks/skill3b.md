Goal: skill PR 3b. The mcp `call` and `list` subcommands already shipped (@adobe/design-data-mcp 1.20.0, merged earlier). Land only the skill half: SKILL.md needs-MCP rows point at `npx -y @adobe/design-data-mcp@<pin> call`, the sync-mcp-pin.mjs guard keeps the pin in step, and a patch changeset for the skill package.
Bead: spectrum-design-data-9fe.6.1.
Source: the patch is on origin branch skill-call-follow-up (commit eae5ce6b3, combined with the mcp change already merged: take ONLY tools/design-data-skill changes). Do not re-add any tools/design-data-mcp change. The SKILL.md MCP pin already moved to 1.20.0 in the 0.63.17 release: re-check on origin/main what is already there and apply only what is missing.
In scope: tools/design-data-skill (SKILL.md rows, sync-mcp-pin.mjs and its test), one changeset. Skill snapshot files under tools/design-data-skill/skills/design-data/references are regenerated at release time only: never hand-edit them.
Out of scope: mcp code, sdk/, release.yml, new guideline content.
Constraints: JS only, ESM, AVA; a stray file-mode change on tools/design-data-mcp/src/cli.js may appear: never commit it. No internal ids in public PR text. No Cargo bump. If nothing is left to do on origin/main, STOP and report.
Stop if: the patch needs an mcp change that is not in 1.20.0.
