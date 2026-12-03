STATUS: ready
HOST: grenda
VARIANT: sdk
CONFLICT: G4 (sdk/core/src/visual.rs, one slice at a time), G5 if CLI-visible

Goal: engine supports textDecoration "line-through" so calendar unavailable days can draw it.
Bead: qkj5.341. Verified 2026-12-03: visual.rs ~4213 still allows only underline, none.
In scope: visual.rs scene text node + SVG/JS renderer parity, spec text component-visuals.md, one test, then data: calendar recipe isUnavailable drawn (drop notVisual) with the strikethrough thickness token from layout.json if resolvable; changeset.
Out of scope: Figma rotated-line variant, other components, qkj5.467 (serial after PR 2286 on visual.rs).
Constraints: new value is additive, every existing render byte-identical (render-compare --changed --sample 10 --jobs 2); wasm-visual: report size delta, never raise budget (hck9.17 headroom); CARGO_BUILD_JOBS=3 NEXTEST_TEST_THREADS=3; Cargo bump only per orchestrated-work.md CLI section.
Precedent: PR 2112 (stack-child engine edge cases), the underline path in visual.rs; test with a mutation check removing the branch.
Stop if: JS and wasm renderers cannot match without a bigger change, or headroom is below the delta: report.
