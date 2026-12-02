STATUS: ready
HOST: grenda
VARIANT: sdk
CONFLICT: G4 (sdk/core visual.rs and text metrics: serialize behind any engine slice)

Goal: free about 2 KB raw and gzip in the wasm-visual engine with byte-identical renders and spec sheets, so engine slices fit the 528,000 raw / 201,100 gzip budget.
Bead: hck9.17 (Bead: none on Grenda). Pain: PR 2286 (+1,905 raw, CI 529,258) and #2277.
In scope: dead code, duplicated diagnostic strings, formatting helpers, tables in sdk/core visual engine; measure with scripts/build.mjs (CI authoritative; hosts differ up to 3 KB, report CI too).
Out of scope: raising the budget (never); behaviour change; new features.
Constraints: run render-compare on a sampled matrix plus every golden: zero diffs; CARGO_BUILD_JOBS=3, render-compare --jobs 2.
Precedent: #2171 text-metrics compaction, p6ga.17.1 wasm size work.
Stop if: any render or sheet byte changes; revert that edit.
