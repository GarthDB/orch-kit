Goal: Behavior contracts for tag and tag-group.
Bead: spectrum-design-data-hd0g.7.4 (child of hd0g.7). Scoping memo: ~/orch-kit/reports/memo-hd0g.7-scoping-2026-11-29.md, slice C-tags.
Owner decisions (final, do not re-ask): A912 tag-group is role list with listitem items (SWC sp-tags; unverified: check it and note any difference in the questions block; no new role). A913 tag-group choose mode none; the tag isSelected stays display only (no selectionMode option added). A914 a dismiss intent on the tag emits 'remove'; the adapter binds Delete/Backspace and moves focus after removal; no schema key changes.
In scope: behaviors/tag.json (role listitem; isDisabled; isRemovable facet; dismiss intent guarded by removable and not disabled, emit remove; the clear/remove button press -> dismiss) and behaviors/tag-group.json (collection slot default, item "tag", roving traversal, no wrap, first/last, choose none); conformance vectors with mutation checks; regenerated registry_data.rs and sections.rs A499 exceptions if tests require; registry/behavior-exemptions.json if listed; minor changeset.
Out of scope: tag-field, focus after removal (adapter), key schema changes, other sdk/core Rust.
Constraints: data-only; no Cargo bump, never touch requires.cli; renders and spec sheets byte-identical (render-compare --changed, spec-sheet --all vs origin/main). Tick the CLA box.
Precedent: close-button, toast dismiss (#2275), swatch-group, accordion #2176.
Stop if: the collection needs item removal in the runner: report, do not edit the engine.
