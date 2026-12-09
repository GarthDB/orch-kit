STATUS: planned (waits on Q1 in ~/orch-kit/reports/memo-hd0g-phase7-2026-12-09.md)
Goal: E1 (A576). Add a component-level `intents` field to behavior contracts and have the spec-sheet read it before the accessibility block. No data change.
Bead: spectrum-design-data-hd0g.8 (file child "Phase 7 E1: contract intents").
In scope: packages/design-data-spec/schemas/behavior.schema.json (top-level `intents`, items registered in registry/intents.json); spec/behavior-contract.md field table (`intents` row leaves "No home") and spec/registry.md:67; SPEC-118 resolves the ids against intents.json; sdk/core/src/behavior.rs AccessibilityView gains `intents`; sdk/plugins/spec-sheet/src/sections.rs:409 reads the contract's intents first and falls back to the block; a conformance valid/invalid fixture; changeset.
Out of scope: deleting any accessibility block; other sheet fields (E2).
Constraints: specs and sheets byte-identical (no contract sets intents yet); wasm-behavior headroom rule A5/A10 if behavior.rs grows; no requires.cli change.
Precedent: hd0g.36.1 (spec+schema+lint only PR); A499 sheet-from-contract work in sections.rs:342-387.
Stop if: Q1 is answered as "derive from role" (c), which needs a registry, not a field; or the wasm budget is short.
