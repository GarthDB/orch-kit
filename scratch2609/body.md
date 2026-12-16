## Description
Gives every component (97), field (33), mode set (3), mode (7) and registry term (814) a version 4 `uuid`: 954 in all, in 178 existing files. Modes change from a string to `{ "name", "uuid" }`. Nothing else in any file changes: the diff is `uuid` insert lines plus the three mode-set `modes` arrays. `sdk/core/src/registry_data.rs` (generated, embeds the registry) is regenerated with `sdk/scripts/generate-registry-data.js`, so the CLI's embedded registry now carries the uuids. No Rust source, no Cargo bump, `requires.cli` untouched.

## Related Issue
Follows the schema slice that made `uuid` optional on these records (#2606).

## Motivation and Context
Names and ids stay the lookup keys; a uuid lets a record survive a rename, the way token uuids already do.

## How Has This Been Tested?
All commands run from `packages/design-data` unless noted, with one release CLI (this branch) on a base checkout (`origin/main` at 72be7c3e8) and on this head; outputs compared (validate and validate-dataset sorted, line numbers stripped).

- Head minus uuid keys equals base, JSON-normalised, in all 178 changed files (`node ~/orch-kit/reports/p3d-verify.mjs`: mismatches 0). `git diff origin/main --stat`: 180 files, 1738 insertions, 3 deletions (the 3 are the mode-set `modes` lines); prettier clean.
- Uniqueness: 954 new uuids, 0 duplicates among themselves or against any uuid in the repo's JSON. (Repeated uuids exist only between copies of the same token in `design-data-spec/conformance` fixtures, as on main.)
- Identical base vs head: `validate ./tokens --components-path ./components --relationships-path ./relationships --visuals-path ./visuals --icons-path ./icons` (2301 lines, exit 0), `validate-dataset .` (1927 lines), `status --path ./tokens`, `primer .` (same mode names `light*|dark|wireframe`, etc.), `dump-legacy-keys ./tokens`, `migrate legacy-output ./tokens --output <dir>` (tree identical), `spec-sheet --all --output <dir>` (92 sheets, tree identical; run from repo root).
- `migrate legacy-verify ./tokens --reference ../tokens/src`: OK. `legacy-output` equals `packages/tokens/src`.
- Platforms ios, react-spectrum, web-components: `validate-manifest --platform <p>` valid, `platform diff <p>` output identical, `platform apply <p> --out <dir>` differs only by the uuid lines and the mode-set restructure.
- `node sdk/scripts/generate-registry-data.js --check` was out of date after the data change; regenerated, now "up to date". Head CLI rebuilt with it and the whole battery above re-run: unchanged.
- render-compare: `node tools/render-compare/render-compare.mjs --changed --sample 10 --jobs 2 --pr-cli $HOME/sdd-targets/p3d/release/design-data`: cases run 9458, identical 9458, distinct SVG 5110 / 5110, diffs 0, png sample 20 compared 0 differ, spec-sheet 75 components rows lost/gained/regrouped 0/0/0, PASS.
- Mutation check: not applicable, no new behavior or binding (data only). The existing schema and cache tests from the schema slice cover object-form modes.
- design-data skill snapshot: its generator (`cd tools/design-data-skill && node scripts/build-snapshot.mjs`) adds the uuid to the 97 committed component references (+46 bytes each, one-line JSON); with the uuid removed all 97 equal the old files. Committed here. `pnpm exec ava` in that package: 41 passed; `design-data-skill:test` is in the pr-gate table below.
- Changeset: `@adobe/spectrum-design-data` minor and `@adobe/design-data-wasm` patch; linter and check-data-bump pass.
- Migration script (not committed): `~/orch-kit/reports/p3d-backfill.mjs <packages/design-data dir> [--check]`; text-level insert after each `name` / `id` line, skips a record that has a uuid, so a second run adds 0 (`--check` printed `missing 0`).

Overlap: #2557 edits action-button, button and clear-button components; #1454 edits many components, fields and registries. Both touch the same files; whichever merges second rebases (the uuid line is a separate insert after `name`/`id`).

### pr-gate 1bf0df46d vs 72be7c3e8

| Check | Result |
|---|---|
| design-data CLI | /Users/garthdb/sdd-targets/p3d/debug/design-data (design-data 0.64.1) |
| sdk:lint | passed |
| sdk:fmt-check | passed |
| spectrum-hub-fetcher:test | passed |
| design-data:test | passed |
| root:check-us-spelling | passed |
| platform-capture:test | passed |
| design-data:legacy-output | passed |
| design-data-skill:test | passed |
| sdk:test-doc | passed |
| root:test-studio-guide-examples | passed |
| design-data:validate | passed |
| design-data-mcp-eval:test | passed |
| root:test-react-spectrum-manifest-tokens | passed |
| root:test-swc-manifest-tokens | passed |
| figma-spec-plugin:test | passed |
| root:test-platform-recipes-e2e | passed |
| root:validate-platform-recipes | passed |
| sdk:test | passed |
| moon ci (5 min) | PASS |
| legacy output unchanged | PASS |
| changeset linter | PASS |
| changeset check-data-bump | PASS |
| CLI version / requires.cli | PASS (only generated sdk/core/src/registry_data.rs changed: data-only, no bump needed) |

The two PR-body rows are checked against the PR itself (pre-review.sh: no FAIL). Moon cache was cleared before this run; nothing is cached.

## Types of changes
- [ ] Bug fix (non-breaking change which fixes an issue)
- [x] New feature (non-breaking change which adds functionality)
- [ ] Breaking change (fix or feature that would cause existing functionality to change)

## Checklist:
- [x] I have signed the [Adobe Open Source CLA](https://opensource.adobe.com/cla.html).
- [x] All new and existing tests passed.


