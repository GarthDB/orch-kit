STATUS: ready
HOST: local
VARIANT: data
CONFLICT: G4 registry_data.rs/bindings/web.json only if a new registry id is added (PR 2475 typeahead is open on those: rebase after it merges)

Goal: behavior contract for tag-field (collection in a popup plus tags) on the merged popup engine.
Bead: hd0g.7.13 (parent hd0g.7). Verified 2026-12-07: packages/design-data/behaviors/tag-field.json absent on origin/main; R-list (hd0g.6.6, PR 2397) is merged.
In scope: behaviors/tag-field.json, conformance vectors, changeset. Reuse tag/tag-group contracts for the tags, combo-box for the popup and virtual focus, text-field for typing; read reports/memo-hd0g.6-overlays-scoping-2026-12-01.md first.
Out of scope: typeahead (hd0g.6.9, parked), engine edits, group activate event (hd0g.6.13), tag removal beyond what tag-group already models.
Constraints: data-only, no Cargo bump, no requires.cli change. Renders and sheets byte-identical. behavior test --all on base and head; mutation-check each vector. New registry id: one-line reason in the PR body.
Precedent: PR 2451 (picker, combo-box), 2316 (tag, tag-group), 2397 (popup engine), 2410 (virtual focus).
Stop if: it needs a runner or schema change, or a meaning decision (file needs-decision, park).
