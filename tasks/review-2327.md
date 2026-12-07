# Review PR 2327: flat items option on picker and combo-box (hd0g.6.5, A953 a)

Goal: review PR 2327, branch feat/picker-combo-box-items. Data-only. Author report: the PR body. components/picker.json and combo-box.json gain an `items` array option mirroring menu's (label, icon, description, value, isSelected, hasIcon, isDisabled, isUnavailable; hasThumbnail left out); `items` added to notVisual in visuals/picker.json and combo-box.json (it cleared a SPEC-066 baseline warning); minor changeset plus a patch for design-data-wasm.
Bead: hd0g.6.5. Out of scope: behavior contracts for picker/combo-box, visuals, sdk/.
In scope: that diff.
Focus: (1) read CI and the pr-gate table first, compare with the PR body; (2) the items shape against menu's items option field by field, and against React Spectrum S2 Picker/ComboBox items (is dropping hasThumbnail right? say so); (3) notVisual is the right way to clear SPEC-066 (the popover is not drawn) and does not hide a real gap; (4) render-compare --changed independently: renders byte-identical, spec sheets differ ONLY by the new `items | array` row in picker and combo-box (diff both sheets yourself); (5) validate warnings before/after; changeset kinds right (check-data-bump); (6) the PR body's EXPECTED block, if any, matches the real differences.
Stop if: any render changes.
