# Hub S7: collections drawn per item in the playground and replay

Goal: for collection components (radio-group, tabs, accordion, side-navigation; also checkbox-group, segmented-control, action-group if they have a contract and a recipe with a collection slot), the hub Behavior tab draws every item and updates each one live as the runner's per-item state changes, in both the live playground and the replay bar.
Bead: spectrum-design-data-hd0g.34.7 (parent hd0g.34). Today these components show only panels (group focused index, per-item facets) with no per-item picture.

What exists on main:

- sdk/wasm-behavior (Session in the browser); snapshots carry `group` (focused index, per-item options/facets/aria) for collections.
- The explorer playground (PR 2367): sdk/plugins/site/assets/behavior-play.js, index.html; backend.js builds a RenderRequest (options + states list mapped from interaction flags via the facets registry stateName).
- The slim render engine (sdk/wasm-visual) takes `slots` fills: `{"<slot name>": [{"component": "radio-button", "options": {...}}]}` drawn by the recipe's slot parts; slot keys are slot NAMES (radio-group: "default"), not part ids. The CLI shows the same via `design-data render --slots '<json>'`.
- The explorer skips collection slots today (content-controls.js ~:38); earlier work added a demo field on component slots and explorer demoSlots (beads qkj5.399, p6ga.57).
- Behavior contracts declare `collection: { slot, item, choose, traversal }` (e.g. radio-group: slot "default", item "radio-button").

In scope:

1. MEASURE FIRST: with the CLI (or the engine in Node), render radio-group, tabs, accordion and side-navigation with 3 slot fills whose item options differ (one selected, one disabled, one focused via states if items take states). Check the SVG shows each item with its own state. If the solver/recipes can't draw per-item options or states in a slot fill (e.g. item states not supported in fills, focus ring on one item), STOP and report with the exact gap and images; do not change core or recipes.
2. If it works: map each snapshot's group items to slot fills (item component from the contract's `collection.item`, options from the item's options, item-level interaction states if the fill supports them; the focused item's keyboard focus), using the collection's slot name. Keep the 3-item default the explorer/runner already uses unless the contract or demo data says otherwise.
3. Wire it into the playground stage and the replay bar so every step redraws the items.
4. Text alternative for the drawn group lists each item ("radio group: Radio 1, checked; Radio 2; Radio 3, disabled").
5. Tests: pure mapping tests (snapshot -> slots JSON) for radio-group and tabs, and one end-to-end in Node with the real wasm-behavior + wasm-visual: navigate-next on radio-group changes which item renders selected.

Out of scope: core, sdk/wasm-*, recipes, behavior data, /specs/.

Constraints:

- One semantics: JS only maps snapshots to render requests.
- MacBook load rule: ONE heavy job at a time (cargo, wasm, hub build, pr-gate, render-compare); wait inside your turn while the 1-minute load is above 10.
- render-compare: existing renders must not change; run render-compare --changed --jobs 2 once, or explain why it can't be affected.
- CLI version: if you change sdk/plugins/site (Rust), decide at FINALIZE time: main's sdk/cli version tagged -> bump to next patch; untagged -> no bump (main is 0.63.17, untagged, as of this brief). JS-only changes under sdk/plugins/site/assets still count as CLI-visible (the site is embedded in the CLI): apply the same rule. Never touch requires.cli.
- Verify in a browser: build the hub once, serve dist on a free port, drive radio-group and tabs with Obscura; capture the text alternative and item states per step in the report.
- No spec or schema text. No new dependencies.

Stop if: measure-first shows a solver or recipe gap (report it), or wasm-visual's slot API can't express per-item state.
