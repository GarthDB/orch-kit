STATUS: ready
HOST: grenda
VARIANT: sdk
CONFLICT: G4 sdk/core/src/visual.rs (and recipe validator rule for SPEC-060); no open PR touches it (checked 2026-12-07)

Goal: recipes allow a container root above a repeated item, sized nested parts, and a border drawn over children.
Bead: 5m92.5.1.6 (parent 5m92.5.1). Blocks accordion explicit container root and thumbnail T1; those data follow-ups are separate beads, not this PR.
In scope: (1) SPEC-060 accepts a top-level container root with a repeat child, one root per repeat today; (2) nested non-root column boxes get sized (opacity-checkerboard nested in thumbnail drew 24x16 instead of its width); (3) container stroke drawn over children where the part asks for it (position pin). Engine tests in sdk/core/tests with minimal fixtures.
Out of scope: changing accordion or thumbnail recipes/data, new components, CLI bump.
Constraints: every existing component render byte-identical (render-compare sampled plus accordion and thumbnail); register any new rule in default_rules(); report wasm-visual size delta, never raise the budget (main is already tight: see hck9.17). New behavior is opt-in by data, not by default.
Precedent: PR 2006 (engine slice 1: second stroke, stack layout, pin-aware selection), 2309 (impliesState).
Stop if: wasm-visual headroom cannot absorb it: report the delta and park.
