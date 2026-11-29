# Spec generator: Markdown and JSON export via the CLI

Goal: `design-data spec-sheet` (or a sibling flag) can emit portable spec artifacts for a component: a Markdown file and a JSON file (the versioned component-token-spec JSON schema from 11k.7.12) for tickets, PRs and AI tooling, built from the existing spec-sheet model (hzje.11).
Bead: 11k.7.14 (none on this host: task text is here)
In scope: sdk/plugins/spec-sheet (model to Markdown and JSON renderers), the CLI flag(s) in sdk/cli, tests in sdk/cli/tests/cli_spec_sheet.rs, docs for the flag in the CLI help and the sdk/cli README, changeset.
Out of scope: Code Connect links (11k.7.15), new sheet sections, any change to the existing SVG/sheet output (byte-identical), Cargo bump, requires.cli, sdk/core/src/visual.rs and behavior.rs, sdk/wasm and sdk/wasm-visual (must not depend on the new code; report the wasm size delta, expected 0).
Constraints: the JSON must validate against the existing component-token-spec schema in packages/design-data-spec; Markdown must pass the repo remark format; both outputs deterministic (stable ordering, no timestamps); `spec-sheet --all` before and after shows no change to the existing outputs; new tests with a mutation check; every new CLI flag documented. Follow the CLI version section of orchestrated-work.md: do NOT bump Cargo (main's 0.63.11 is untagged).
Precedent: #2276 and #2252-style spec-sheet changes (cli_spec_sheet.rs tests), the spec-sheet model PRs for hzje.11 and the 11k.7.12 schema PR.
Stop if: the sheet model cannot express a section without changing existing outputs; or the JSON schema needs a change (then report: that is a spec change for Garth).
