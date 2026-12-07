Goal: behavior contracts for standard-dialog and takeover-dialog (open state, Escape dismiss,
title label), and exempt tray as deprecated. Bead: spectrum-design-data-hd0g.6.1 (child of hd0g.6).
In scope: `components/{standard,takeover}-dialog.json` `isOpen`; `behaviors/standard-dialog.json`,
`behaviors/takeover-dialog.json` (+ optional `behaviors/patterns/dialog.json`);
`behaviors/bindings/web.json` role `dialog` Escape → dismiss; `conformance/behavior/{both}.json`
with pins and `bindings/web/dialog.json`; `registry/behavior-exemptions.json` tray; spec
paragraph; changeset (minor).
Out of scope: alert-dialog (Q1), initial/return focus, trap, modal, outside press (R-ovl),
recipes and visuals, sdk/ hand edits.
Constraints: `.ai/rules/orchestrated-work.md`; render-compare `--changed` byte-identical,
including spec-sheet Keyboard rows; verify Escape-on-keydown for both dialogs in RA S2 and SWC at
pinned versions and cite them; spec text makes it a click merge.
Precedent: #2275 toast (isOpen in component + contract), #2310 exemption, tooltip Escape binding.
Stop if: a sheet changes, takeover (fullscreen) does not close on Escape in S2 (binding is per
role: ask), or a runner change is needed.
Owner decisions: none needed for this slice (uses existing vocabulary). Open overlay questions (alertdialog role, modal trap, dismiss model) belong to later slices: do not decide them here.
Changesets: @adobe/spectrum-design-data minor plus @adobe/design-data-wasm patch (check-data-bump), plus @adobe/design-data-spec when spec text or conformance changes. The registry_data.rs-only CLI row is excluded in pr-gate now; no Cargo bump.
