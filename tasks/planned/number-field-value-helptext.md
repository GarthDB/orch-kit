# Number-field: add helpText option, bind value and help text in the recipe

STATUS: ready
HOST: local
VARIANT: data
CONFLICT: G1 (number-field fixtures only)

Goal: stop the number-field recipe from borrowing the request label for the value (stopgap, PR 2026); the stepper/help-text parts get drawn in a follow-up slice.
Bead: qkj5.296 (decision A252, 2026-11-21: add value and helpText options). Related, NOT this slice: qkj5.368 (stepper buttons, in-field-button, error icon, placeholder).
In scope: packages/design-data/components/number-field.json (value option already exists at ~line 113; add helpText option, string); visuals/number-field.json value part binds option value, help-text part binds helpText (visibleWhen helpText set); regenerate fixtures/components/number-field/; data MINOR changeset.
Out of scope: stepper, error icon, placeholder (qkj5.368); other components; sdk/ changes; requires.cli.
Constraints: renders of every other component byte-identical (run render-compare sampled); number-field baseline changes need a one-line reason in the PR body; compare against Figma NumberField with FIGMA_TOKEN (data/Figma work stays on this host); no hand edits of generated files.
Precedent: PR 2026 (the label stopgap being removed); PR 2277 (recipe + option + changeset flow, bd show 5m92.49); a per-component fixture split PRs 2261, 2262.
Stop if: the engine cannot bind a numeric option to text (report, do not change sdk/); Figma value text style disagrees with the token the recipe uses (list as source conflict, do not pick).
