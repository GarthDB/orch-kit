STATUS: ready
HOST: grenda
VARIANT: quick-fix
CONFLICT: none (verification run, report only; no file edits expected)

Goal: prove legacy token output is unchanged after the color split on switch, checkbox and radio-button.
Bead: 5m92.22.19 (parent 5m92.22). Splits merged: PR 38fb8cde (checkbox, radio-button color plus attribute); switch earlier.
In scope: on origin/main run legacy-verify, `legacy-output` diff -rq against packages/tokens/src, and roundtrip-verify for those three components; check legacy.rs ~722, ~966, ~1107 and naming.rs:229 (output keys on name.legacyKey; scope.property is copied but unused for keys). Report pass/fail with command output summaries; also check the 39 legacyKey records.
Out of scope: fixing any diff (file a bead per diff), the other components.
Constraints: no PR unless a one-line test or doc fix is needed; no Cargo bump; build dir /Volumes/FERRIS-DATA/targets/<slug>, CARGO_BUILD_JOBS=3 NEXTEST_TEST_THREADS=3.
Precedent: reports/colorsplit-trial-2026-12-04 (trial method and artifacts; same BASE_SHA idea, use current main).
Stop if: a legacy key differs: stop and report the exact keys before touching anything.
