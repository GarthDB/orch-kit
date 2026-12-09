# rustci-2: Run the Rust-dependent node tasks in their own parallel job

## Goal
Take figma-spec-plugin:test, root:test-platform-recipes-e2e, root:validate-platform-recipes, root:test-{swc,ios,react-spectrum}-manifest-tokens, sdk-wasm-visual:test, sdk-wasm-behavior:test and the design-data-mcp* tests off the box that compiles and lints Rust. This removes CPU contention, and these tasks (up to 10 min) must not become the new critical path after rustci-1.

## Bead
TBD under the same epic, with `bd dep add` on rustci-1.

## In scope
- `.github/workflows/ci.yml`: a `rust-integration` job (or a 2-way `moon ci --job N --jobTotal 2` matrix) running those targets, with the same setup and warm cache, added to the `Rust` aggregator's `needs`.
- Split the `.github/ci-targets.json` rust list into sub-lists if that's needed (and update `check-ci-coverage.mjs` so it still enforces full coverage).

## Out of scope
- Making any test non-gating, changing latency or size budgets, changing test code.

## Constraints
- Every target that gates today still gates through `Rust`. The legacy-output `git status` check stays in the job that runs `design-data:legacy-output`.
- pr-gate keeps mapping its targets to the right job name (check the `job=Node/Rust` mapping in `tools/pr-gate/pr-gate.sh`).

## Precedent
- rustci-1's aggregator. moon CI job splitting: https://moonrepo.dev/docs/guides/ci

## Stop if
- A target silently drops out of CI (compare the moon "Tasks: N completed" totals before and after on the same commit).
- The wasm-visual latency test gets flakier in the new job (record 5 runs).
