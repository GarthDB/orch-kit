# Shared interaction-flag diagram in /specs/

Goal: one generated state diagram of the interaction layer every pointer/keyboard control shares (the `interactive` pattern: hovered, pressed, focusVisible), shown once in /specs/ and linked from each contract's state-diagram note, which today only says the flags are a separate layer and are not drawn.
Bead: spectrum-design-data-hd0g.34.11 (parent hd0g.34). Decided by Garth (A10, A27).

What exists on main:

- core `sdk/core/src/behavior/explore.rs` (bounded BFS over a contract's own facets; interaction facets excluded on purpose), `behavior/graph_svg.rs` (layered SVG with data-node/data-edge ids), `behavior/session.rs` (Session); CLI `design-data behavior graph <component>`.
- Spec sheet (sdk/plugins/spec-sheet) emits a `diagram` block in each contract's "States, interactions and responsive behavior" section with a table fallback and a note.
- Hub /specs/ (docs/hub-prototype/specs/: index, sheet.html, sections.js) renders sheets, the coverage board and keyboard/ARIA map.
- `packages/design-data/behaviors/patterns/interactive.json`: transitions focus (via keyboard -> focusVisible true; otherwise false), blur, press-start/press-cancel/press-end (press-end raises press only when pressed), pointer-enter/leave (needs pointer-hover).
- Prototype sketch (archify, 2026-12-01): rest, keyboard focus, pressed, press raised, hovered; this diagram is the place for it.

In scope:

1. Generate the diagram by exploring with the real runner, not by reading the pattern table: explore a component whose contract adds nothing beyond `interactive` + `press` (e.g. button) over the interaction facets only, OR add a small option to the explorer (e.g. a `Layer::Interaction` / explicit facet set) that explores the interaction facets instead of the contract's own. Nodes = combinations of hovered/pressed/focusVisible reached; edges = intents (focus via keyboard/pointer, blur, press-_, pointer-_), with `press` raised shown on press-end. Keep it bounded and deterministic. Changes stay in explore.rs/graph_svg.rs (or a new module) — NOT behavior.rs or session.rs (Orchestrator session 14's queue owns those).
2. Output: CLI `design-data behavior graph --layer interaction` (or similar) and a /specs/ page or index section that draws it with a table fallback (same accessibility as the contract diagrams). Each contract sheet's diagram note links to it.
3. Tests: the interaction graph has the expected nodes/edges (keyboard focus -> focusVisible; pointer focus doesn't; press-end without press-start raises nothing), determinism, and ids present.

Out of scope: behavior data, recipes, the explorer playground, wasm-behavior (unless you need nothing there: don't touch it).

Constraints:

- One semantics: the diagram comes from stepping the runner.
- MacBook load rule: ONE heavy job at a time; wait inside your turn while the 1-minute load is above 10.
- render-compare: sheets change only by the note link (every contract sheet) plus any new block; declare them in a render-compare-expect block and run render-compare --changed --jobs 2 once (or the contract components only if the full run is too slow; say which).
- CLI version: decide at FINALIZE time: main's sdk/cli version tagged -> bump to the next patch; untagged -> no bump (main is 0.63.17 untagged as of this brief). Never touch requires.cli.
- Spec-sheet schema: if a new block kind or field is needed, STOP and report (that makes the merge Garth's click); prefer reusing the existing `diagram`, `table` and prose blocks.
- No new dependencies.

Stop if: exploring the interaction layer needs a change to behavior.rs or session.rs, or a schema change.
