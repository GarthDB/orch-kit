STATUS: ready
HOST: grenda
VARIANT: sdk
CONFLICT: G4 (sdk/core/src/manifest.rs; serialize with manifest-dangling-relationships), G5 only if you bump the CLI (do not)

Goal: a platform manifest override whose target token was excluded by include/exclude is currently dropped silently. Make that visible and write the application order into the spec.
Bead: none on this host. p6ga.8.10. Verify on origin/main FIRST: sdk/core/src/manifest.rs still has no diagnostic for an unmatched override, and packages/design-data-spec/spec/manifest.md does not state the order include -> exclude -> overrides -> extension tokens. If either is done, STOP and report.
In scope: manifest.rs diagnostic (warning, not error) for an override matching zero tokens after exclusion; the order sentence in spec/manifest.md; rename the test an_override_on_an_excluded_token_is_silently_dropped to assert the warning; a changeset if the CLI output changes.
Out of scope: query keys (p6ga.8.11), dangling relationships (p6ga.8.12), new rule ids, requires.cli.
Constraints: no Cargo bump, no requires.cli change; if you add a rule, register it in default_rules() and a test must fail when it is disabled; report wasm-visual size delta, never raise the budget. CARGO_BUILD_JOBS=3 NEXTEST_TEST_THREADS=3.
Precedent: the manifest apply diagnostics added with #1759 (relationship override/remove by uuid) in manifest.rs.
Stop if: existing platform renders change or the warning fires on the shipped ios manifest.
