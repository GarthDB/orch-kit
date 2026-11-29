# Review PR 2281: 7 deferred golden cases (field error icons, nested icon override)

Goal: review PR 2281, branch test/deferred-goldens-icons. Test data only: 7 new golden cases (text-field/placeholder, text-field/invalid-dark, text-area/placeholder, picker/invalid-disabled, combo-box/icon-calendar, in-field-button/icon-calendar (new golden-cases.json), date-picker/icon-calendar) with new SVGs under sdk/core/tests/fixtures/components/<name>/.
Bead: qkj5 (G7 follow-up from #2271; goldens deferred from #2277)
In scope: the 7 cases; every existing golden SVG hash unchanged (761 before); regeneration changes nothing else.
Focus: (1) look at each of the 7 SVGs (render to PNG) and judge correctness vs Figma (FIGMA_TOKEN in the repo .env): especially picker/invalid-disabled, which locks in a RED error border and RED error icon on a DISABLED picker: check Figma Web POC picker invalid + disabled; if Figma shows gray or no error on a disabled picker, that is a gap proposal and the golden must not be added as-is (say so as CHANGES); (2) mutation checks: remove date-picker with.icon:true, remove the text-field placeholder part, remove text-area placeholder, remove the picker error-icon: each makes ONLY the intended new golden fail (state which); (3) no existing golden or baseline changed; (4) pr-gate vs CI.
Required checks: CI green on final head.
Stop if: an existing golden hash changes.
