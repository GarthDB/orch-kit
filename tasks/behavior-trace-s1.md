# Hub S1: behavior runner trace output

Goal: the behavior runner can report what happened at every step of a conformance vector, not only pass/fail. Add a traced variant of the vector runner in sdk/core and a `--trace json` output on `design-data behavior test`, so the hub site (next slice, S2) can replay vectors step by step and redraw the component at each step.
Bead: spectrum-design-data-hd0g.34.1 (parent hd0g.34, epic hd0g). Plan source: ~/orch-kit/reports/memo-behavior-hub-demo-2026-12-01.md (read sections (a) Runner and (c) PR 1).

In scope:

- sdk/core/src/behavior.rs (and behavior/group.rs if needed): a public trace type and `run_vectors_traced` (or a trace sink threaded through `run_vector`). Per step record: the step as given, `options` after the step, the interaction flags (hovered, pressed, focusVisible), the derived facets, the ARIA state keyed by part (today `aria_state` flattens across parts; keep the flat one for existing callers and add a per-part view), events raised/emitted, and for groups the focused index and per-item options/facets. Also record the start snapshot (step 0). Keep the existing pass/fail result alongside. The memo notes these values are already computed inside `run_vector` (~behavior.rs:1008-1110) and thrown away: this is mostly plumbing, no change to runner semantics.
- sdk/cli: `design-data behavior test --trace json` writes the traces (one object per vector: suite, name, status, steps[]) to stdout or a file; existing output unchanged without the flag. Document the flag in the CLI help and sdk/cli docs/AGENTS.md if commands are listed there.
- Tests: a unit test that the checkbox trace's facets/aria/emit at each `after` step equal that vector's expectations (run over the whole checkbox suite); one group test (radio-group) checking `focused` and item facets in the trace; a CLI test that `--trace json` parses and contains every vector of the suite.

Out of scope: any hub/site/explorer change (S2), a step/session API or making `Run` public (S4/S5), wasm crates (wasm-visual must not change: report its size delta, expect zero), behavior data or contracts, render recipes.

Constraints:

- One semantics: the trace is produced by the same code path that judges the vector; do not add a second evaluator. A vector's pass/fail must be identical with and without tracing (add a test that runs all suites both ways and compares statuses).
- Trace JSON shape is new public surface: keep it small and documented (a short section in packages/design-data-spec or sdk docs is fine, no schema file required unless the repo convention needs one; say which you chose).
- CLI version rule: bump sdk/cli/Cargo.toml + sdk/Cargo.lock only if the current version is already tagged (git ls-remote --tags origin 'design-data-cli@*'); never touch requires.cli. Changeset only for JS packages you touch (probably none).
- Engine PR: falls under the A813 engine auto-merge trial; no spec/schema text change unless you need one (if you do, say so: it turns the merge into a click).

Precedent: run_vectors_with (behavior.rs ~:1176), accessibility_view (~:1617), PR 2325 (hub keyboard/ARIA map, reads behavior data at build time).

Stop if: tracing needs a change to how any vector is judged, or the per-step data is not reachable without restructuring Run/Machine beyond plumbing; report the blocker instead.

Focus (reviewer): one semantics (trace captured inside run_vector, statuses identical with and without tracing); aria_state flat output unchanged for existing callers (it now flattens a per-part view: check ordering/duplicate-key behavior is identical); VectorResult gained a public `trace` field (any exhaustive struct literals or serde output that changed for existing consumers, including sdk/wasm and the spec-sheet plugin); CLI output unchanged without the flag (report moved to stderr only with the flag); trace JSON doc in sdk/cli/AGENTS.md matches the real output; diff stays out of range handling (R-wrap is editing that concurrently).
Required checks: pr-gate on the PR head; wasm-visual .wasm byte size vs origin/main (expect zero delta: measure it, the author did not); run `design-data behavior test --trace json` on checkbox and radio-group yourself and spot-check one vector against its conformance file.
