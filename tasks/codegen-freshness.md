# Quick fix: sdk:codegen freshness must also watch fields/*.json
STATUS: ready
HOST: local
VARIANT: quick-fix
CONFLICT: sdk/moon.yml and .github/ci-targets.json only. A P2a author is editing sdk/core/src/registry.rs and a new test: do not touch those.

Goal: a change that touches only packages/design-data/fields/*.json must trigger the codegen freshness check. Today the `codegen` task in sdk/moon.yml (and codegen-check, ~line 46) lists only registry/*.json as inputs, although sdk/scripts/generate-registry-data.js also reads fields/*.json (every field with a `registry`), so a stale sdk/core/src/registry_data.rs could pass CI after a field-only change.
Bead: none (task id p2a-codegen-inputs). Parent epic wbj5 (P2a spike finding).
In scope: add packages/design-data/fields/*.json (the right glob form for moon inputs, copy the existing style) to the inputs of the codegen and codegen-check tasks in sdk/moon.yml; if .github/ci-targets.json lists inputs or paths for these targets, add the same there; prove it: with moon (`moon query tasks` or `moon run sdk:codegen-check --dry-run` or whatever the repo's moon version supports) show the task's input list includes the fields glob, and show that touching a file in packages/design-data/fields/ marks the task affected (e.g. `moon ci --base origin/main` or `moon query touched-files`/`affected`). Paste the exact commands and output.
Out of scope: any sdk/ source change, the generator script, the generated file, other moon tasks.
Constraints: config only, no CLI bump, no requires.cli, changeset only if the changeset rules require one for CI config (check the linter; most likely none). Run pr-gate on the final head and edit the PR body ONCE with the fresh table headed `### pr-gate <sha> vs <base>`. Mechanical work: keep the diff to the minimum.
Stop if: moon cannot express the input glob the way the existing entries do, or CI Targets Guard fails for a reason you can't explain.
