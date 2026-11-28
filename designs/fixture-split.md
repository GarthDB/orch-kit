# Design: split shared test fixtures per component

Bead: under spectrum-design-data-vyjw.3 ("Split shared snapshot and golden test files").
Status: proposal, 2026-11-28. Author: Grenda session. Read against origin/main.

## Problem

In the two weeks to 2026-11-28, out of 414 merged PRs, these single files were touched by
86 (`fixtures/recipe-snapshots.json`, 366 KB, one map keyed by component), 70
(`component-status-baseline.json`), 61 (`visual_goldens.rs`, 3,876 lines, one `requests()`
with 84 `if name == "..."` branches and 181 custom cases) and 42
(`recipe-lint-baseline.json`). There is also the hand-kept `recipe_tests!` list in
`recipe_snapshots.rs` (one line per recipe, checked by `every_recipe_has_a_test`). Sibling
recipe PRs conflict in these files, forcing merge-main rounds and the G1 and G2 queues in
conflicts.md. The full `recipe_snapshots` run takes 16 to 30 minutes because it cannot be
narrowed to one component, and `visual_goldens` is one test that loops over every component.

## Target layout

One directory per component holds everything a recipe PR touches:

    sdk/core/tests/fixtures/components/<component>/
      snapshots.json      # was recipe-snapshots.json[<component>]  (option set -> hash)
      golden-cases.json   # custom golden cases, was the <component> branch of requests()
      goldens/*.svg       # was fixtures/visual-golden/<component>/*.svg (moved, unchanged)
      baselines.json      # {"status": 3, "lint": {"SPEC-067": 2}, "samePinSet": {...}}

A recipe PR for `tree-view` then writes only under `components/tree-view/`. Two recipe PRs
for different components touch no common file.

- **golden-cases.json** is an array of `{"name": "...", ...request fields}`, in the public
  render-request format that `RenderRequest` (sdk/core/src/visual.rs) already deserializes:
  `size`, `states`, `options`, `label`, `width`, `icon`, `slots`, plus the `colorScheme`
  and `scale` shorthands for `mode`. Omitted fields take the default case's values. The
  three generic cases (default, all-on-dark-mobile, first-values-wireframe) stay in code.
  Adding a golden case becomes a data edit, with no Rust.
- **baselines.json** merges the three per-component baselines. The readers
  (component_status_baseline.rs, recipe_lint_baseline.rs, relationship_option_ties.rs)
  aggregate across the directories. Their totals and ratchet logic stay the same.

## Tests: generated from the data, no hand-kept lists

`recipe_snapshots` and `visual_goldens` switch to `harness = false` with `libtest-mimic`
(a small dev-dependency that works with cargo test and nextest). Each builds one named test
per directory in `packages/design-data/visuals/` at run time: `recipe_snapshots::tree-view`
and `visual_goldens::tree-view`.

- The `recipe_tests!` list and its upkeep go away. `every_recipe_has_a_test` becomes a
  check that every visuals recipe has a `components/<name>/` directory and that no
  directory is orphaned.
- No build.rs change. Generating tests in build.rs would recompile the core crate on every
  data edit.
- Filtering works: `cargo nextest run -p design-data-core --test recipe_snapshots -E
  'test(tree-view)'`, or `cargo test ... -- tree-view`. The tests also run in parallel.
- Regeneration is per component and keeps its env flags:
  `UPDATE_RECIPE_SNAPSHOTS=1 cargo test -p design-data-core --test recipe_snapshots --
  tree-view` rewrites only `components/tree-view/snapshots.json`.
  `VISUAL_PARITY_UPDATE=1` does the same for goldens. A run without a filter regenerates all.

## pr-gate

A new `--components` fast path:
- Components come from the diff (`packages/design-data/{visuals,components,relationships}/<name>.json`
  and `fixtures/components/<name>/`).
- When the diff touches only component-scoped files, it runs the snapshot and golden tests
  for those components first. That takes minutes, not 16 to 30.
- Any token, registry, schema or sdk/ source change still runs everything.
- CI is unchanged. It runs the full suite, so nothing is skipped before merge.

## Migration: a chain of 3 PRs, each byte-identical

Each PR proves it changes no output:
- the union of the new snapshot files equals the old map (a test-only check script, removed after);
- the golden SVGs are unchanged (moved with `git mv`);
- the golden case count is the same (181 custom plus 3 × 75 generic);
- the baseline totals are the same.

| PR | Scope | Removes the conflicts on | Effort | Risk |
|---|---|---|---|---|
| 1 | snapshots.json per component + libtest-mimic for recipe_snapshots + regeneration per component | recipe-snapshots.json (86 PRs), recipe_tests! list | small | low: mechanical split, same hashes |
| 2 | baselines.json per component + the three readers | status, lint and same-pin baselines (70 + 42 PRs) | small | low: same totals and ratchet |
| 3 | golden-cases.json + goldens/ move + libtest-mimic for visual_goldens | visual_goldens.rs (61 PRs) | medium: 84 branches to JSON | medium: done mechanically by a one-off test that writes each component's requests() output as JSON, then is deleted; the case count and SVG bytes must match |

- **Freeze:** while each PR is open, the orchestrator holds new recipe slices that touch that
  PR's files (G1 or G2 in conflicts.md), about a day each. Data slices that touch none of
  them keep running.
- **Docs:** each PR updates the path mentions in `component-visuals.md`,
  `relationship-format.md`, `rules.yaml` (SPEC lint baseline prose), `sdk/cli/AGENTS.md`
  and the generate-source-sans-3.mjs comment. That is a spec-doc edit, so each PR is a
  merge ask, not an A813 auto-merge.
- **No CLI or engine change:** no Cargo version bump, no requires.cli, and `sdk/core/src` is
  untouched (`RenderRequest` is already Deserialize). Cargo.lock gains libtest-mimic as a
  dev-dependency only.
- **After PR 3:** conflicts.md drops G1 and most of G2 for recipe work. pr-gate gains
  `--components` in a small follow-up, or in PR 1 for snapshots.

## Open points for the orchestrator

1. Do you agree that per-component `baselines.json` is better than three per-component files?
   It means one file per component; the cost is that the three readers change at once (PR 2).
2. Name: `fixtures/components/<name>/` (proposed) or keep `fixtures/visual-golden/<name>/`
   and add files there. The new name is clearer, but it moves 75 directories in PR 3.
