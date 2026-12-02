STATUS: ready
HOST: grenda
VARIANT: sdk
CONFLICT: G4 (sdk/core query output only, not behavior.rs/visual.rs), G5 if the CLI changes visibly (needs a bump: follow the CLI version section of orchestrated-work.md)

Goal: make `design-data query` print a compact, limited result by default (full shape behind detail=full), give guideline-list the same limit, and stop a token name being treated as a CI file path in core. Wasm API unchanged.
Bead: 94pk.7 (Bead: none on Grenda; this text is the brief). Remainder of 94pk.1.
In scope: sdk/cli/src/main.rs query + guideline-list handlers, the core path where a token name is read as a file path, CLI tests, docs for the flag.
Out of scope: MCP query/suggest (done in #1891); wasm surface; 94pk.3, 94pk.4.
Constraints: any new or changed rule registered in default_rules() with a disable test; report wasm-visual size delta, never raise the budget; CLI-visible so follow the CLI version section; no requires.cli change. Build with CARGO_BUILD_JOBS=3 NEXTEST_TEST_THREADS=3.
Precedent: #1891 (compact + limit for MCP query/suggest): copy its field set and default limit so CLI and MCP agree.
Stop if: the compact shape needs a Cargo major bump or breaks a conformance vector; report instead.
