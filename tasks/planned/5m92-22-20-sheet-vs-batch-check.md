# 5m92.22.20: permanent sheet-vs-batch consistency check in render-compare
STATUS: ready
HOST: grenda
VARIANT: quick-fix (tools only, no sdk/ source change)
CONFLICT: none in conflicts.md; running author colorengine1 (color split engine PR 1, sheet identity) and PR 2417 touch sheet code in visual.rs, so do not edit visual.rs

Goal: render-compare fails when a spec-sheet block's resolved values differ from the batch render of the same request.
Bead: 5m92.22.20 (bead not on Grenda, this text is the brief). Verified on origin/main 2026-12-05: tools/render-compare has render-compare.mjs, matrix.mjs, selftest.sh and no sheet-vs-batch check.
In scope: add the check to render-compare.mjs (resolved values only; ignore scene/sheet metadata such as relationship.property and uuid, report those as a separate diff list); a selftest.sh case that proves a planted mismatch is caught; README.md section.
Out of scope: fixing disagreements (one-off found 541 of 577 agree; list the 36 as a known-diff file, do not fix), CI workflow changes beyond what the run needs.
Constraints: render --jobs 2, CARGO_BUILD_JOBS=3 NEXTEST_TEST_THREADS=3; do not change render-compare output for existing checks.
Precedent: PR 2417 (sheet context selector identity) explains the known disagreements; render-compare.yml for how the tool is run.
Stop if: the check needs an engine change to read sheet values.
