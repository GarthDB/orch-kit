# checkbox: indeterminate draws with the selected colors, declared in the recipe

Goal: an indeterminate checkbox looks like a selected one, with the rule written in the recipe as an explicit condition, not in the engine and not in the component schema.
Bead: qkj5.30 (read bd show qkj5.30 on this host: notes carry the decision)
Decision (Garth A868 (a), 2026-11-28): recipe condition (isSelected OR isIndeterminate). isIndeterminate stays an option (decided 2026-10-28).
Evidence: sdk/core/src/visual.rs active_states() adds `selected` only for isSelected, so indeterminate hover renders rgb 41 where selected hover renders rgb 19 (bead). RSP Checkbox.tsx: box({isSelected: renderProps.isSelected || renderProps.isIndeterminate}).
In scope: packages/design-data/visuals/checkbox.json (and any other recipe with the same rule: grep isIndeterminate under visuals/); first CHECK whether the recipe condition syntax supports an OR over options (read component-visuals.md and existing recipes); if it does not, STOP and report as an engine gap (do not edit sdk/).
Out of scope: any sdk/ change, the checkbox error colors (qkj5.32), component-height (qkj5.139), goldens in visual_goldens.rs (golden cases are per-component data now: components/checkbox/golden-cases.json: add indeterminate hover/down/focus cases there).
Constraints: indeterminate hover/down/focus must now match selected (rgb 19 not 41 in the cited case); every other render byte-identical (render-compare checkbox full matrix + --changed --sample 10); spec sheet changes explained; mutation check: remove the new condition and show a golden fails; validate and legacy output unchanged.
Precedent: #2280 (recipe condition clause), #2271 (new goldens as data).
Stop if: the condition syntax has no OR.
