# rustci-3: Slow-test hygiene for the top-15 sdk tests

## Goal
Cut summed nextest time from about 3300–3700 s to under 2000 s without weakening any assertion. This lowers the floor for each shard.

## Bead
TBD under the same epic.

## In scope
- The tests with the most summed time (run 48351966996): cli_platform `site_builds_for_every_configured_platform` (173 s), type_style_harness `action_button_matches` and `button_matches`, cli_render_nested `a_recipe_that_nests_itself_is_reported`, cli_spec_sheet (8 tests at 70–82 s each, 644 s for the binary), and recipe_snapshots (tree-view, action-button, action-group, slider).
- Techniques: share one expensive CLI run or fixture per binary (`OnceLock`), call the library in-process where the test isn't about the CLI, and avoid running `--all` when one sheet proves the behaviour, but only when another test already covers the full sweep.
- Measure with `cargo nextest run --workspace` locally and with the CI JUnit output from rustci-1.

## Out of scope
- CI workflow changes, profile/opt-level changes (separate measurement), deleting tests, loosening goldens or tolerances.

## Constraints
- Same assertions, same coverage. Each change lists the before and after seconds. Run render-compare if rendering paths are touched (they shouldn't be).

## Precedent
- `[profile.dev.package."*"] opt-level = 2` in sdk/Cargo.toml (a measured 45% test-time cut, documented in a comment).

## Stop if
- A speed-up needs reduced coverage (for example dropping platforms from the sweep with no other test covering them). That is an owner decision.
