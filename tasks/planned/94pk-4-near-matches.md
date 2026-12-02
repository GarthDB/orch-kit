STATUS: ready
HOST: local
VARIANT: quick-fix
CONFLICT: none of G1-G6

Goal: in the design-data agent MCP, return nearest ids with a note when component-search or an unknown property in resolve/query finds nothing ("toolbar" -> action-bar), and ship the routing paragraph (check design-data before editing spacing, color, size or type; say so if tools are missing) in the plugin docs.
Bead: 94pk.4. Verified on origin/main 2026-12-02: tools/design-data-agent-mcp/src has no near-match code; suggest_token in src/tools/read.js uses ds.suggest.
In scope: tools/design-data-agent-mcp/src/tools/read.js (+ tests in test/read.test.js), README.md, skills/design-data/SKILL.md, llms.txt.
Out of scope: CLI query output (94pk.7), relationship context in results (94pk.3), Rust/wasm change.
Constraints: no sdk/ change; changeset for @adobe/design-data-agent-mcp (patch); keep tool output shape backward compatible (new field `nearest`, empty-result stays []).
Precedent: #1891 (MCP query/suggest output work) for style and tests; the harness in design-data-mcp-eval for the routing paragraph numbers (8.7 -> 4.7 calls before first design-data call).
Stop if: near matches need a new wasm API; report instead.
Run: moon run design-data-agent-mcp:test, then pr-gate.
