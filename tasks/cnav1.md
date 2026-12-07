Goal: Behavior contract for side-navigation; exempt bottom-navigation-android.
Bead: spectrum-design-data-hd0g.7.1 (child of hd0g.7). Memo: ~/orch-kit/reports/ memo-hd0g.7 scoping (content below, no need to read it).
In scope:
- packages/design-data/behaviors/side-navigation.json: collection slot default, inline item (extends interactive; part row: role link, tab-stop, press activates); facet 'current' from isSelected; item semantics aria-current map true->page (A769 note on hd0g.12: side-navigation stays link items with aria-current); choose mode from selectionMode like action-group; NO traversal (focus moves by Tab only).
- Conformance vectors + mutation checks; registry facets (regenerated registry_data.rs is expected).
- registry/behavior-exemptions.json: bottom-navigation-android reason deprecated (A777 precedent; deprecatedIn 1.0.0-draft).
- sdk/cli/src/spec_sheet/sections.rs A499 exceptions as the accordion PR did, if tests require. Minor changeset.
Out of scope: nesting (level, disclosure-button; waits for R-tree), container landmark role, bindings changes, any other sdk/core Rust.
Constraints: data-only; renders and spec sheets byte-identical (render-compare --changed and spec-sheet --all vs origin/main). No Cargo bump, never touch requires.cli. Tick the CLA box.
Precedent: accordion #2176 (inline item, A499 exceptions), action-group #2256 (selection facet), toolbar A792.
Stop if: the item contract needs a runner change, a new role, or selectionMode multiple makes aria-current ambiguous: report, do not edit the engine.
