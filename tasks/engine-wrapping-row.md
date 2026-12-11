# Engine: wrapping row layout for the visual recipe engine
STATUS: ready
HOST: grenda
VARIANT: sdk
CONFLICT: G4 sdk/core/src/visual.rs (layout code near :4453) and component-visual.schema.json; other G4 slices on other files may run. Check no open PR edits visual.rs layout.

Goal: add a wrapping row so children of varying width flow to the next line (tag-group: tags wrap). 
Bead: spectrum-design-data-p6ga.77 (parent p6ga). Bead not on this host.
Verified: visual.rs layout `direction` accepts only row, column, stack, grid (visual.rs:4453); `overflow: wrap` is text only (:5157). Read the tag-group author's note in the brief below.
In scope: a new direction value (propose `wrap`, or a `wrap` prop on row: pick the one that fits the schema and spec with the least change) with the gap prop used for both axes; schema (component-visual.schema.json), spec text in component-visuals.md, engine layout, size/measure behavior (width bound from the parent), unit tests plus a golden using a throwaway fixture or a test-only recipe (do NOT add tag-group.json: that is a separate slice), conformance case, changeset (spec minor, CLI visible).
Out of scope: tag-group recipe, other layout modes, text wrapping.
Constraints: CLI-visible sdk work: follow the CLI version section of orchestrated-work.md (main is 0.63.26 untagged-ahead: do not bump). requires.cli never touched. Existing renders byte-identical: run `node tools/render-compare/render-compare.mjs --changed --jobs 2` and quote it. wasm-visual size delta reported, never raise the budget. Mutation-check the wrap break rule.
Precedent: how the grid direction was added (git log -S'"grid"' on visual.rs).
Stop if: it needs a measure-pass redesign (report and park).
