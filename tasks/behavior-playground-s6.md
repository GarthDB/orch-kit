# Hub S6: live behavior playground (layout A)

Goal: a live Behavior tab in the hub component explorer where you drive a component yourself (keys, clicks, hover, intent buttons) and every panel reacts, running the real behavior runner in the browser via sdk/wasm-behavior.
Bead: spectrum-design-data-hd0g.34.6 (parent hd0g.34). Plan memo: ~/orch-kit/reports/memo-behavior-hub-demo-2026-12-01.md, (b) concept 1 and (d) risks. Figma layout A (decided, A13): https://www.figma.com/design/GgcmLhKOpZmknnloXMGroj?node-id=7-3201 (read it with the Figma MCP get_screenshot / get_metadata if you can; the open-questions frame is node 7-3709).

Owner decisions (do not reopen):

- A13 layout A: Behavior becomes a 4th explorer tab (next to Usage / Anatomy / Specs & Tokens). One live stage; the accessibility panel, facets, event log, live diagram and keyboard/ARIA map all react to it; the existing vector replay becomes a bar at the bottom of the tab. /specs/ stays a static generated sheet (only add a deep link from the sheet's diagram to the explorer tab).
- A14 one shared diagram renderer: draw the live diagram with sdk/wasm-behavior's graphSvg (core graph_svg); the page only adds/removes highlight classes for the current node and the last edge taken. No JS graph layout.
- A961 / A964: the runner runs only through sdk/wasm-behavior, lazy-imported when the tab opens; wasm-visual untouched. On /spios/ (no iOS bindings file) show intent buttons only, no key labels, and say keys are adapter-owned on this platform.
- Never reimplement runner logic in JS: JS turns DOM events into Session steps (input steps with key + phase, intents, pointer-enter/leave, press-start/end) and renders snapshots.

What exists on main: sdk/wasm-behavior (PR 2359; check its README/exports: session construction from JSON contract/patterns/contracts/bindings/start, step, snapshot, graph, graphSvg; errors name the bad argument); the explorer Behavior section with vector replay (sdk/plugins/site/assets/behavior-replay.js, index.html, backend.js sends a states list and maps interaction flags through the facets registry stateName); the site writes behavior/<component>.json (contract summary, vectors, traces); keyboard/ARIA map data used by /specs/ (PR 2325).

In scope:

- Site generator (sdk/plugins/site): write whatever the browser runner needs per component (contract, patterns it extends, other contracts it references, platform bindings) alongside or inside behavior/<component>.json; keep the size small (report dist/ and zip growth). Copy/serve the wasm-behavior pkg into the hub dist (docs/hub-prototype/build.mjs) with a cache-busted URL like the other assets.
- Explorer UI (layout A): Behavior tab; drive area with its own focus scope (Tab into it; keys go to the Session, not to the stage's own shortcuts; Escape leaves it); clicks and hover on the drawn component map to press-start/press-end and pointer-enter/leave; intent buttons for every intent the contract handles; redraw the stage from snapshot options + interaction flags (same mapping as replay); accessibility panel as live text (role, ARIA attributes by part, focusable/focused item); facets; event log (aria-live polite, throttled; "Space up -> press-end -> activate -> change {isSelected:true}"); live state diagram with highlight classes; keyboard/ARIA map with the pressed key's row lit; a Reset button; replay as the bottom bar (reuse behavior-replay.js; picking a vector can highlight its path on the diagram if cheap, else leave a note).
- Collections (radio-group, tabs, accordion) may show panels without a per-item picture (S7 covers slot fills); say what they show.
- Accessibility of the page: real buttons; text alternative for the drawn component from the snapshot ("checkbox, checked, keyboard focus"); live regions polite and throttled; visible focus; label every key with its platform ("Space (web)").
- verify-dist MARKER for one playground asset; moon inputs include wasm-behavior's pkg.
- Tests: node tests for the event-to-step mapping and snapshot rendering helpers (pure functions), and one end-to-end in Node with the real wasm: driving checkbox with Space down/up toggles it and the log/aria text match the runner snapshot.

Out of scope: changes to core, wasm-behavior's Rust (if it lacks an export you need, STOP and report), wasm-visual, behavior data, /specs/ beyond the deep link, S7 per-item drawing.

Constraints:

- MacBook load rule: ONE heavy job at a time (cargo, wasm build, hub build, pr-gate, render-compare); wait inside your turn while the 1-minute load is above 10.
- Verify in a browser: build the hub once, serve dist statically on a free port, drive /rsp/?c=checkbox and /rsp/?c=switch with Obscura (keys, click, hover), and check the panels; put short evidence (text captured from the panels, screenshot paths outside the repo) in the report.
- render-compare: the explorer change should move no existing render or sheet (besides the deep link text if any); run render-compare --changed --jobs 2 once, or explain why not.
- CLI version: sdk/plugins/site is part of the CLI. Decide at FINALIZE time: main's sdk/cli version tagged -> bump to next patch; untagged -> no bump. Never touch requires.cli.
- No spec or schema text. No new dependencies.
- Report dist/ and zip size growth; the zip must stay well under the deploy upload limit.

Stop if: wasm-behavior lacks an export the playground needs, or keyboard handling in the drive area cannot be isolated from the stage's shortcuts without restructuring the explorer.
