# Hub S5: wasm-behavior, the browser build of the behavior runner

Goal: a separate, lazy-loaded WebAssembly package that runs the real behavior runner in the browser through the public `Session` API, so the hub's live playground (S6) can drive a component with keys, clicks and intents and redraw it. It also exports the state-diagram SVG from the shared renderer so the live diagram and the /specs/ one are the same code.
Bead: spectrum-design-data-hd0g.34.5 (parent hd0g.34). Planning memo: ~/orch-kit/reports/memo-behavior-hub-demo-2026-12-01.md (sections (a) "wasm packages", (c) PR 5, (d) Size).

Owner decisions (do not reopen):

- A961: the runner lives in the browser as a separate lazy-loaded module with its own budget test. `sdk/wasm-visual` is NOT touched and its budget is NOT raised (about 2 KB gzip headroom).
- A13: end-state layout A, playground leads in an explorer Behavior tab (S6 builds the UI; Figma mock https://www.figma.com/design/GgcmLhKOpZmknnloXMGroj?node-id=7-3201).
- A14: one shared diagram renderer: export the SVG from core's `behavior/graph_svg.rs` (PR 2357) so S6 only adds highlight classes; no JS layout.
- A17: start now, in parallel with hd0g.34.10 (Orchestrator session 14's author 3d90b2cc on Grenda is rewriting `run_vector` on top of `Session` in sdk/core/src/behavior.rs and behavior/session.rs).

What exists (main 9266ceb64): `sdk/core/src/behavior/session.rs` (public `Model`, `Session`: new, step, snapshot; rustdoc lists step forms and errors), `behavior/explore.rs` (bounded BFS, `Limits`, `truncated`), `behavior/graph_svg.rs` (layered SVG), the CLI `design-data behavior graph`. `sdk/wasm-visual` is the pattern to copy (cdylib crate, wasm-bindgen, `scripts/build.mjs web`, `test/budget.test.mjs`, AGENTS.md rules).
The memo measured the runner as a separate crate at 372,499 B raw / 125,239 B gzip before any trim, mostly `RegistryData::embedded()` (every registry as JSON text); first call 11.6 ms including registry init in Node.

In scope:

- New crate `sdk/wasm-behavior` (workspace member), modelled on `sdk/wasm-visual`: wasm-bindgen exports for a session (construct from a component's contract + patterns + bindings + start options/items; `step(json)`; `snapshot()` returning the trace-step JSON shape), the graph JSON and SVG for a component (`explore` + `graph_svg` with explicit `Limits`), and the platform bindings for key resolution. Data in: decide whether the module embeds the behavior data (contracts, patterns, bindings) or takes it as JSON from the page (the site already writes `behavior/<component>.json`); prefer taking JSON from the page if it keeps the wasm small, and say which and why.
- Trim the embedded registry to what the runner needs (facets, intents, environment, capabilities, whatever the runner actually reads): measure before and after.
- `package.json`, `scripts/build.mjs`, moon tasks (build, test), README and AGENTS.md (rules: lazy import only; never imported by wasm-visual consumers; no runner logic in JS).
- Tests: a budget test with its own cap (set the cap from the measured size plus a small margin, documented); a parity test in Node that replays the checkbox, switch, radio-group and toast conformance suites (plain + web key suites) through the wasm Session and compares every step snapshot with `design-data behavior test --trace json` output; an init-time measurement printed (not a hard assertion unless stable).
- Report: raw and gzip size before and after the trim, init time, first-step time.

Out of scope: any hub/explorer UI (S6), changes to `sdk/wasm-visual` or `sdk/wasm`, behavior data or contracts, and edits to `sdk/core/src/behavior.rs` or `behavior/session.rs` internals (34.10 owns them). Small additive public helpers in core OUTSIDE those two files are fine if needed (e.g. a constructor taking JSON in a new module); say exactly what and why. If you truly need a change inside session.rs, STOP and report instead.

Constraints:

- One semantics: the wasm only calls core; no reimplementation of runner logic in JS or in the wasm glue.
- Load rules (MacBook, Garth's working machine): at most ONE heavy job at a time (cargo build/test, wasm build, pr-gate, render-compare); check uptime before each and wait while the 1-minute load is above 10.
- Render-compare: the change should move no pixel or sheet; run `render-compare --changed --jobs 2` once at the end under the load rule, or explain why it is unnecessary (e.g. no file the renderer reads changed).
- CLI version: decide at FINALIZE time (main's sdk/cli version tagged → bump to next patch; untagged → no bump). Likely no CLI change at all; say so. Never touch requires.cli.
- Changeset: only if a published JS package changes. The new package should be `private: true` unless there is a reason to publish (say so).
- If 34.10 merges before you finish: merge origin/main, rerun your tests and the parity test.
- No spec or schema text.

Stop if: the trimmed module is still above 200 KB gzip, or the Session cannot be built from JSON without editing session.rs; report numbers and options.
