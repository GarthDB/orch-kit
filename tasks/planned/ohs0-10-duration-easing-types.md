STATUS: ready
HOST: grenda
VARIANT: sdk
CONFLICT: G4 only if it edits sdk/core/src; G5 if CLI-visible; schema + spec = owner click-merge

Goal: add duration and easing token types and type the 19 SWC animation records.
Bead: ohs0.10. PR 2427 merged (the start gate). Verified 2026-12-06: no duration or easing in packages/design-data-spec/schemas/token-types/.
In scope: schemas/token-types/duration.json (DTCG duration) and easing.json (DTCG cubicBezier); add both to the tokenTypeSchema enum in token.schema.json; sdk/plugins/dtcg/src/lib.rs schema_to_dtcg_type mapping; conformance fixtures valid/invalid; spec text; then set the right $schema on the 19 SWC animation records (14 durations like 130ms, 5 cubic-bezier) in platforms/web-components/extensions/tokens/swc-only.tokens.json; changeset.
Out of scope: ohs0.8 drift check, docs/site/public/schemas copy unless the repo syncs it by script, other platforms.
Constraints: every new rule or type registered where the existing types are (grep one existing type, for example opacity, across the repo and mirror every hit); CARGO_BUILD_JOBS=3 NEXTEST_TEST_THREADS=3; wasm-visual: report size delta, never raise budget; no requires.cli change.
Precedent: how opacity or multiplier was added (git log -S multiplier on token-types); PR 2427.
Stop if: DTCG output of the new types needs a format decision (cubicBezier array form): report.
