STATUS: ready (after radio error-state mv5p.5 and field-label static mv5p.6; touches shared field baselines)
HOST: macbook
VARIANT: data
CONFLICT: G1 text-field and text-area (relationships, visuals, fixtures/components/<name>/); G3 only if a shared token alias is added

Goal: text-field and text-area draw their placeholder in gray-600 (owner A14 a, 2026-12-09; bead qkj5.448 source conflict).
In scope: find the placeholder colour records (text-area.json part "placeholder" near line 2585; text-field equivalent) that bind neutral-subdued-content-color-default (gray-700); repoint to the gray-600 colour. Check whether a semantic token already resolves to gray-600 (search packages/tokens/src for {gray-600}); if none, bind the palette gray-600 directly via the same $ref pattern the repo uses for palette colours and list the missing semantic token as a gap (do not invent a token). Check light and dark. Search-field, number-field, combo-box placeholders: list them, change only if they use the same token and the same conflict.
Out of scope: disabled placeholder colour (disabled-content-color in both sources), other states.
Constraints: visible change in placeholder text colour only (light and dark): render-compare --changed summary, list the diffs, show 0 others; baselines with one-line reasons; changeset.
Evidence: React Spectrum S2 TextField.tsx (::placeholder gray-600, forced colors GrayText); SWC gen 2 text-field.css `.swc-TextField-input::placeholder { color: token("gray-600") }`, disabled disabled-content-color. Design not confirmed: list as such.
Stop if: the placeholder colour is not a separate record (shared with the value text colour).
