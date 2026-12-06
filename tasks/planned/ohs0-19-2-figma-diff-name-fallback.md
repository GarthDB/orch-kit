STATUS: ready
HOST: grenda
VARIANT: sdk
CONFLICT: none (sdk/plugins/figma only; G5 if the CLI output changes)

Goal: figma diff falls back to name.property when no legacyKey matches, then re-measure iOS.
Bead: ohs0.19.2. Verified 2026-12-06: sdk/plugins/figma/src/import/diff.rs resolves by legacy_key only (lines 178-261, 424).
In scope: name.property fallback in diff.rs for platform-extension records (about 58 of 138 iOS Figma-only names have no legacyKey); unit test with a platform-extension record; re-run on the iOS snapshot and report compared names (today 357, expected up toward 447) and Figma-only count.
Out of scope: the metrics report figma section (ohs0.13.4), new flags, Figma exporter.
Constraints: existing diff output for legacyKey-matched names is unchanged (test); CARGO_BUILD_JOBS=3 NEXTEST_TEST_THREADS=3; Figma checks are not verified on Grenda (no token): use the committed snapshot only and say so.
Precedent: PR 2443 (F2: --name-rule codesyntax-web and --mode-map), the same file.
Stop if: the fallback makes two names resolve to one record (ambiguity): report counts.
