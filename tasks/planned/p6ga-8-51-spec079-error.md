STATUS: ready
HOST: grenda
VARIANT: sdk
CONFLICT: G4 (sdk/core/src/validate/rules/spec079.rs only); G5 if a CLI bump is needed

Goal: promote SPEC-079 platform-recipe-resolves from warning to error.
Bead: p6ga.8.51. Verified on origin/main 2026-12-04: the warning shipped (design-data-spec CHANGELOG, PR 1585), spec is at 7.15.0, so the "release published" gate is met. spec079.rs still emits warning(); SPEC-079 is still in GUARDED_RULES.
In scope: severity error in sdk/core/src/validate/rules/spec079.rs (module doc says "a warning for now") and packages/design-data-spec/rules/rules.yaml; drop SPEC-079 from GUARDED_RULES in .github/scripts/validate-platform-recipes.mjs (keep its fixture .github/scripts/fixtures/platform-recipes-spec079.json passing); conformance expected output and any sdk test asserting warning; spec MINOR changeset saying it is now an error and linking the release (PR 1585) that introduced the warning.
Out of scope: SPEC-077/078, other rules, new checks.
Constraints: run design-data:validate with --platform ios on the real iOS manifest: if it now reports SPEC-079 errors, STOP and list them (do not fix platform data here). Follow the CLI version section of orchestrated-work.md; report wasm-visual size delta.
Precedent: PR 1585 (added SPEC-079/080); PR 2052 (manifest_extensions rule + conformance).
Stop if: the iOS manifest or any platform fixture produces SPEC-079 diagnostics today.
