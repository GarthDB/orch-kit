# Hub S2: behavior vector replay in the component explorer

Goal: in the hub component explorer on /rsp/, a "Behavior" section lists a component's conformance vectors; choosing one steps through it with ◀ ▶, redrawing the live component at each step and showing expected next to actual (facets, ARIA, emit, focused). Toggles first: checkbox, switch, radio-button, action-button, link, button.
Bead: spectrum-design-data-hd0g.34.2 (parent hd0g.34). Plan: ~/orch-kit/reports/memo-behavior-hub-demo-2026-12-01.md, sections (a) "From contract state to render", (b) concept 3, (c) PR 2. Prerequisite merged: PR 2339 (core `run_vectors_traced` / `run_dir_traced`, `design-data behavior test --trace json`; trace shape documented in sdk/cli/AGENTS.md "behavior test --trace").

Owner decisions (already made, do not reopen):

- A962: the hub may ship the conformance vectors publicly (about 31 KB gzip per platform).
- A963: replay and the later playground live in the component explorer; the keyboard/ARIA map, state diagram and coverage board live in /specs/.
- A964: /spios/ shows intents only, no key labels (iOS has no bindings file). For this slice: /spios/ may show the replay without key labels, or skip the section; say which.
- A961: no runner code in wasm-visual (about 2 KB gzip headroom). This slice uses build-time traces only; never reimplement the runner in JS.

In scope:

- sdk/plugins/site (the `design-data site` generator): write `behavior/<component>.json` per component that has a contract and a visual recipe: a short contract summary (parts, roles, facets) plus each vector (name, steps) and its trace, produced by calling core's traced runner (not by shelling out to the CLI). Components with no contract get no file.
- Step to render mapping: options from the trace step; `states` = the interaction flags that are true, mapped through the facets registry's `stateName` (hovered->hover, pressed->down, focusVisible->keyboard-focus; read the mapping from the registry, do not hard-code it).
- docs/hub-prototype explorer (sdk/plugins/site/assets/index.html and its JS, backend.js): `backend.js` sends a list of states instead of a single `[q.state]`; a Behavior section with the vector list, ◀ ▶ buttons, step text, expected vs actual table with pass marks, PASS/FAIL/not-applicable badge. Collections (radio-group, tabs) may show the table without a picture for now (S7 covers slot fills).
- Moon inputs: the hub build task must hash packages/design-data-spec/conformance/behavior/** and behavior data.
- docs/hub-prototype/scripts/verify-dist.mjs: add one MARKER string from a generated behavior file (e.g. a checkbox vector name).

Out of scope: wasm-behavior and live playground (S5/S6), state diagram (S4), collections slot fills (S7), /specs/ pages, behavior data or contracts, recipes.

Measure first, and report numbers:

1. Combined-state rendering: before relying on it, render checkbox/switch/button with `hover`+`keyboard-focus` and `down`+`selected` (CLI render or the engine) and look at the SVG/PNG; if a combination is wrong or the solver rejects it, STOP and report with images instead of working around it.
2. dist/ growth from the new behavior files (expect under 1 MB) and the zipped dist size; confirm the zip stays well under the deploy upload limit (bd memory hub-prototype-deploy). Do not deploy.

Accessibility of the demo: step controls are real buttons; the drawn component gets a text alternative from the step ("checkbox, checked, keyboard focus"); the step result text is in an aria-live=polite region; label keys with their platform ("Space (web)").

Constraints:

- MacBook is near its limits: at most ONE heavy job at a time (cargo build, hub build, render-compare); CARGO_BUILD_JOBS=3, render-compare --jobs 2. Run render-compare --changed only if the change can move a rendered pixel of existing pages (backend states list): it should not; say what you ran.
- CLI version: sdk/plugins/site is part of the CLI. 0.63.14 is on main and UNTAGGED, so do NOT bump Cargo. Never touch requires.cli. Changeset only for JS packages you touch (hub-prototype is private: probably none).
- No spec or schema text.
- No new dependencies; plain JS in the existing explorer style; Spectrum Web Components controls already bundled are fine.

Precedent: PR 2325 (hub /specs/ keyboard/ARIA map and coverage board from behavior data at build time), PR 2339 (trace).

Stop if: combined states render wrong, the site generator cannot reach core's traced runner without a new public API beyond what 2339 added, or dist growth exceeds 3 MB.
