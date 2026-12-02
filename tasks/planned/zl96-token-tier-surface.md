STATUS: ready
HOST: grenda
VARIANT: sdk
CONFLICT: G4 (query/resolve output), G5 if CLI-visible

Goal: show a token's effective tier (declared vs derived) in query and resolve results, MCP tool descriptions and the design-data skill.
Bead: zl96 (Bead: none on Grenda). Already on origin/main 2026-12-02 (do NOT redo): `tier=` query filter (sdk/core/src/query.rs:331) and primer allowed_token_tiers / implies_token_tier (sdk/core/src/primer.rs:50-53), from #1932. Remaining: tier in query and resolve result rows, MCP descriptions, skill text, 3 spec doc updates.
In scope: sdk/core result structs for query/resolve (token_tier::effective_raw), sdk/cli output, tools/design-data-agent-mcp descriptions + skills/design-data/SKILL.md, spec docs naming tier.
Out of scope: changing how tier is derived; wasm API break.
Constraints: additive fields only; report wasm-visual size delta, never raise; follow the CLI version section if CLI output changes; changeset.
Precedent: #1932 (tier model), #1891 (MCP output shape).
Stop if: adding the field changes an existing conformance vector's expected output; report the list first.
