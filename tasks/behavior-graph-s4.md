# Hub S4: generated behavior state diagram

Goal: every behavior contract gets a generated state diagram, built by exploring the contract with the real runner (not by re-reading the transition table), shown in the spec sheet's "States, interactions and responsive behavior" block (today a "Manual." placeholder).
Bead: spectrum-design-data-hd0g.34.4 (parent hd0g.34). Plan: ~/orch-kit/reports/memo-behavior-hub-demo-2026-12-01.md, section (b) concept 2 and (c) PR 4. Prerequisites merged: PR 2339 (traced runner), PR 2345 (hub replay), PR 2325 (/specs/ map and coverage board).

Owner decisions (do not reopen): A963 the state diagram lives in /specs/ (spec sheet). A961 no runner code in wasm-visual. No new dependencies (no Mermaid, ELK, XState): hand-written layered SVG layout in Rust.

Prototype findings (archify, 2026-12-01; hand-drawn from contracts; images in the opencode temp dir, not needed):

1. Host prop changes (isDisabled, isReadOnly, isIndeterminate, isOpen) are not intents but the picture needs them: draw them as dashed "host" edges, separate from intent edges.
2. Interaction flags (hovered, pressed, focusVisible from the interactive pattern) are a separate layer: do NOT take the product with the contract's own facets. One shared interaction diagram, and per contract a diagram over its own facets only.
3. Collections need a concrete item count to draw: use 3 items (radio-group: one state per selected index, navigate-next/previous with wrap).
4. Labels read best as `intent [guard] / emit`; blocked events (guard false) as a grey self-loop or a note, not a node per blocked state.
   Toast: dismiss and timeout to closed; timeout only when autoDismissible. Checkbox: unchecked <-> checked on activate, indeterminate -> checked or unchecked by isSelected.

In scope:

- sdk/core/src/behavior.rs (+ a new submodule, e.g. behavior/explore.rs): a small public step API (a `Session` wrapping `Run`: new from contract + start options/items, `step(step)`, `snapshot()` reusing the S1 trace snapshot type), and an explorer: BFS from the contract's start states over its intents (and host option changes for the contract's boolean `state` options), nodes = distinct contract facet values (exclude interaction facets), edges = intent with guard label and emitted events; bounded: numeric options bucketed (min/mid/max), collections at 3 items, a node cap with a "truncated" flag. Deterministic output order.
- sdk/cli: `design-data behavior graph <component> [--format json|svg]`.
- sdk/plugins/spec-sheet: replace the Manual placeholder for components with a contract by the SVG plus a table fallback (accessibility: the table carries the same edges); keep "Manual" text where no contract exists. Platform-agnostic: intents only, no keys.
- Tests: checkbox graph has exactly nodes {unchecked, checked, indeterminate} and the activate edges with the disabled/readOnly guard; toast has the timeout edge only when autoDismissible; radio-group 3 nodes with wrap; a determinism test (two runs identical); spec-sheet snapshot for checkbox.

Out of scope: wasm-behavior and playground (S5/S6), hub explorer changes, behavior data or contracts, keys/bindings.

Constraints:

- One semantics: exploration steps through the same Run code; no second evaluator.
- Engine serial queue on behavior.rs: the orchestrator tells you if another slice (R-wrap, R-grid, 9fe.24) merges first; then merge origin/main and rerun the gate. Keep your diff in a new submodule plus a thin Session; do not touch range, grid or traversal logic.
- Spec-sheet output changes for every contract component: run tools/render-compare/render-compare.mjs --changed --jobs 2 and quote its summary; differences are expected only in the interaction block of spec-sheet rows.
- CLI version: decide at FINALIZE time: compare `git show origin/main:sdk/cli/Cargo.toml | grep ^version` with `git ls-remote --tags origin 'design-data-cli@*'`; bump to next patch only if main's version is tagged. Never touch requires.cli.
- Engine PR under the A813 trial: no spec/schema text unless needed (say so).
- wasm-visual: report size delta (expect zero).

Stop if: exploring needs a change to how vectors are judged, or graphs for checkbox/switch/toast/radio-group exceed ~20 nodes (report counts instead of tuning).

Orchestrator session 14 conditions (binding):
1. Additive behavior.rs diff: the public Session type wrapping Run goes in a NEW module (e.g. sdk/core/src/behavior/session.rs; exploration in behavior/explore.rs). In behavior.rs only minimal visibility changes (pub(crate) to pub, re-exports, a mod line). Do not touch range, grid, traversal, intent handling or the registry. In flight on the same files: R-wrap #2349 (range), R-grid (traversal in group.rs/behavior.rs), bound-value #2340 (schema + SPEC-127): whoever merges second rebases and reruns the gate.
2. The A2UI validation engine (9fe.24) builds on your Session next (it adds commit/validate/reset intents and an input step): keep the Session API small, stable and documented with rustdoc (new, step, snapshot; what a step accepts; error cases).
3. Render-compare: sheet differences expected ONLY for components that have a behavior contract; declare them in a render-compare-expect block (see tools/render-compare/README.md); every other sheet and every render byte-identical.
4. Bounded BFS: a state cap AND a depth cap, with a clear `truncated` flag in JSON and a visible note in the SVG/table, so no contract can hang the CLI or the sheet build.
