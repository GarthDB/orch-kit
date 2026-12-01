STATUS: ready
HOST: grenda
VARIANT: sdk
CONFLICT: G4 (sdk/core/src/manifest.rs; start only after manifest-override-excluded-warn merges)

Goal: apply_platform_manifest does not flag relationships whose $ref token was excluded by include/exclude; they dangle and render resolves nothing. Report them as a diagnostic at apply time.
Bead: none on this host. p6ga.8.12. Verify on origin/main FIRST that no such diagnostic exists (look for the test a_relationship_may_point_at_an_excluded_token); if done, STOP.
In scope: manifest.rs diagnostic listing relationship uuid and excluded token; turn the known-gap test into an assertion on it; short spec line in spec/manifest.md.
Out of scope: pruning relationships (decision not made: flag only), the per-platform lint p6ga.8.2, override warning (p6ga.8.10).
Constraints: warning only; no Cargo bump, no requires.cli change; new rule registered in default_rules() with a disable test; report wasm-visual size delta. CARGO_BUILD_JOBS=3 NEXTEST_TEST_THREADS=3.
Precedent: PR #1759 diagnostics in manifest.rs; visual-env-mode-set-restrictions task (p6ga.8.43) for how CLI handlers surface restrictions.
Stop if: the shipped ios manifest produces more than a handful of warnings (report the count instead of suppressing).
