# 5m92 color-data-bugs: remaining 5m92.22.23 data bugs (one small PR each)
STATUS: ready
HOST: macbook
VARIANT: data
CONFLICT: G1 meter, radio-button, action-button (one PR per component; they can run in parallel)

Goal: the pre-existing data bugs behind the color split identity merges are fixed.
Bead: 5m92.22.23 (item 3 done in #2409; item 5 card goes to 5m92-card-type-color).
In scope: (1) meter: static-black/white indicator content-color records 735baec9 and 428576e3 sit on part track: move them to the indicator/fill part. (2) radio-button: control records on color-900/1000-negative get the isError pin. (4) action-button: 4 container records on transparent white/black 800/900 get staticColor (and attribute). Find the sixth bug in ~/orch-kit/reports/colorsplit-trial-2026-12-04/ on Grenda.
Out of scope: other SPEC-128 attribution, recipe changes beyond the selector that binds a moved record.
Constraints: render-compare --changed summary in every PR; a render change needs a one-line reason.
Precedent: #2409.
Stop if: a fix changes a rendered pixel in a way the bead does not describe; the sixth bug needs an owner call.
